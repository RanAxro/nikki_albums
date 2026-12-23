
import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/widgets.dart";
import "package:vector_math/vector_math_64.dart";
import "dart:math" as math;


/// Controls the transformation and animation of a [SilkyInteractiveViewer].
class SilkyInteractiveViewerController extends TransformationController{
  SilkyInteractiveViewerController(){
    addListener(_handleValueChanged);
  }

  static const double _decayLogFactor = 12;
  static const double _snapScaleThreshold = 0.0001;
  static const double _snapTranslationThreshold = 0.05;

  TickerProvider? _vsync;
  Ticker? _ticker;
  Size? _viewportSize;
  Duration? _lastElapsed;
  bool _applyingMatrix = false;
  double _minScale = 0.8;
  double _maxScale = 2.5;
  double _wheelZoomFactor = 400;
  Duration _duration = const Duration(milliseconds: 600);
  Alignment _alignment = Alignment.center;

  double _targetScale = 1;
  Offset _targetTranslation = Offset.zero;
  _ScaleToAnimation? _scaleToAnimation;
  _PendingScaleTo? _pendingScaleTo;
  bool _pendingScaleToScheduled = false;

  double? _panZoomScale;
  final Map<int, Offset> _touchPositions = <int, Offset>{};
  double? _previousTouchDistance;
  Offset? _previousTouchFocalPoint;

  double get minScale => _minScale;
  double get maxScale => _maxScale;
  double get wheelZoomFactor => _wheelZoomFactor;
  Duration get duration => _duration;
  Alignment get alignment => _alignment;

  bool get _usesCustomZoom{
    return switch(defaultTargetPlatform){
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };
  }

  /// Animates the transformation back to the identity matrix.
  void reset({
    Duration? duration,
    Curve curve = Curves.easeOutCubic,
  }){
    _stopTicker();
    _pendingScaleTo = null;
    _panZoomScale = null;
    _touchPositions.clear();
    _previousTouchDistance = null;
    _previousTouchFocalPoint = null;
    final double currentScale = value.getMaxScaleOnAxis();
    final Vector3 currentTranslationVector = value.getTranslation();
    final Offset currentTranslation = Offset(
      currentTranslationVector.x,
      currentTranslationVector.y,
    );
    _targetScale = 1;
    _targetTranslation = Offset.zero;
    _animateTo(
      startScale: currentScale,
      targetScale: 1,
      startTranslation: currentTranslation,
      targetTranslation: Offset.zero,
      duration: duration ?? _duration,
      curve: curve,
    );
  }

  /// Animates a uniform scale to [scale], clamped to [minScale] and [maxScale].
  ///
  /// The scene point under [alignment] remains fixed during the transformation.
  /// When omitted, [alignment], [duration], and [curve] use the configured
  /// defaults.
  void scaleTo(
    double scale, {
    Alignment? alignment,
    Duration? duration,
    Curve curve = Curves.easeOutCubic,
  }){
    if(!scale.isFinite){
      throw ArgumentError.value(scale, "scale", "must be finite");
    }
    final Size? viewportSize = _viewportSize;
    if(viewportSize == null || viewportSize.isEmpty){
      _pendingScaleTo = _PendingScaleTo(
        scale: scale,
        alignment: alignment,
        duration: duration,
        curve: curve,
      );
      _schedulePendingScaleTo();
      return;
    }
    _pendingScaleTo = null;

    final double nextScale = clampDouble(scale, _minScale, _maxScale);
    _stopTicker();
    _syncTargetFromValue();

    final Alignment targetAlignment = alignment ?? _alignment;
    final Offset focalPoint = targetAlignment.alongSize(viewportSize);
    final double currentScale = value.getMaxScaleOnAxis();
    final Vector3 currentTranslationVector = value.getTranslation();
    final Offset currentTranslation = Offset(
      currentTranslationVector.x,
      currentTranslationVector.y,
    );
    final Offset scenePosition = Offset(
      (focalPoint.dx - currentTranslation.dx) / currentScale,
      (focalPoint.dy - currentTranslation.dy) / currentScale,
    );
    final Offset nextTranslation = _clampTranslation(
      viewportSize,
      nextScale,
      Offset(
        focalPoint.dx - scenePosition.dx * nextScale,
        focalPoint.dy - scenePosition.dy * nextScale,
      ),
    );

    _targetScale = nextScale;
    _targetTranslation = nextTranslation;

    _animateTo(
      startScale: currentScale,
      targetScale: nextScale,
      startTranslation: currentTranslation,
      targetTranslation: nextTranslation,
      duration: duration ?? _duration,
      curve: curve,
    );
  }

  void _animateTo({
    required double startScale,
    required double targetScale,
    required Offset startTranslation,
    required Offset targetTranslation,
    required Duration duration,
    required Curve curve,
  }){
    final bool alreadyAtTarget =
        (targetScale - startScale).abs() < _snapScaleThreshold &&
        (targetTranslation - startTranslation).distance <
            _snapTranslationThreshold;
    final Ticker? ticker = _ticker;
    if(alreadyAtTarget || duration <= Duration.zero || ticker == null){
      _applyMatrix(targetScale, targetTranslation);
      return;
    }

    _scaleToAnimation = _ScaleToAnimation(
      startScale: startScale,
      targetScale: targetScale,
      startTranslation: startTranslation,
      targetTranslation: targetTranslation,
      duration: duration,
      curve: curve,
    );
    _lastElapsed = null;
    ticker.start();
  }

  void _attach({
    required TickerProvider vsync,
    required double minScale,
    required double maxScale,
    required double wheelZoomFactor,
    required Duration duration,
    required Alignment alignment,
  }){
    assert(_vsync == null);
    _vsync = vsync;
    _ticker = vsync.createTicker(_onTick);
    _configure(
      minScale: minScale,
      maxScale: maxScale,
      wheelZoomFactor: wheelZoomFactor,
      duration: duration,
      alignment: alignment,
    );
    _stopTicker();
    _syncTargetFromValue();
  }

  void _configure({
    required double minScale,
    required double maxScale,
    required double wheelZoomFactor,
    required Duration duration,
    required Alignment alignment,
  }){
    _minScale = minScale;
    _maxScale = maxScale;
    _wheelZoomFactor = wheelZoomFactor;
    _duration = duration;
    _alignment = alignment;
  }

  void _setViewportSize(Size size){
    _viewportSize = size;
    _schedulePendingScaleTo();
  }

  void _schedulePendingScaleTo(){
    final Size? viewportSize = _viewportSize;
    if(_pendingScaleTo == null ||
        _pendingScaleToScheduled ||
        viewportSize == null ||
        viewportSize.isEmpty){
      return;
    }
    _pendingScaleToScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((Duration _){
      _pendingScaleToScheduled = false;
      final _PendingScaleTo? pendingScaleTo = _pendingScaleTo;
      final Size? viewportSize = _viewportSize;
      if(pendingScaleTo == null ||
          _vsync == null ||
          viewportSize == null ||
          viewportSize.isEmpty){
        return;
      }
      _pendingScaleTo = null;
      scaleTo(
        pendingScaleTo.scale,
        alignment: pendingScaleTo.alignment,
        duration: pendingScaleTo.duration,
        curve: pendingScaleTo.curve,
      );
    });
  }

  void _detach(TickerProvider vsync){
    if(!identical(_vsync, vsync)){
      return;
    }
    _stopTicker();
    _ticker?.dispose();
    _ticker = null;
    _vsync = null;
  }

  void _handleValueChanged(){
    if(_applyingMatrix){
      return;
    }
    _stopTicker();
    _syncTargetFromValue();
  }

  void _syncTargetFromValue(){
    final Matrix4 matrix = value;
    _targetScale = matrix.getMaxScaleOnAxis();
    final Vector3 translation = matrix.getTranslation();
    _targetTranslation = Offset(translation.x, translation.y);
  }

  void _handlePointerDown(PointerDownEvent event){
    if(!_usesCustomZoom){
      return;
    }
    if(event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.touch){
      _beginInteraction();
    }
    if(event.kind == PointerDeviceKind.touch){
      _touchPositions[event.pointer] = event.localPosition;
      _updateTouchBaseline();
    }
  }

  void _handlePointerMove(PointerMoveEvent event){
    if(!_usesCustomZoom ||
        event.kind != PointerDeviceKind.touch ||
        !_touchPositions.containsKey(event.pointer)){
      return;
    }
    _touchPositions[event.pointer] = event.localPosition;
    if(_touchPositions.length != 2){
      return;
    }

    final List<Offset> positions = _touchPositions.values.toList(growable: false);
    final double distance = (positions[0] - positions[1]).distance;
    final Offset focalPoint = (positions[0] + positions[1]) / 2;
    final double? previousDistance = _previousTouchDistance;
    final Offset? previousFocalPoint = _previousTouchFocalPoint;
    _previousTouchDistance = distance;
    _previousTouchFocalPoint = focalPoint;

    if(previousDistance == null ||
        previousFocalPoint == null ||
        previousDistance <= 0 ||
        distance <= 0){
      return;
    }
    _transformTargetBy(
      distance / previousDistance,
      previousFocalPoint,
      focalPoint,
    );
  }

  void _handlePointerUp(PointerEvent event){
    if(!_touchPositions.containsKey(event.pointer)){
      return;
    }
    _touchPositions.remove(event.pointer);
    _updateTouchBaseline();
  }

  void _updateTouchBaseline(){
    if(_touchPositions.length != 2){
      _previousTouchDistance = null;
      _previousTouchFocalPoint = null;
      return;
    }
    final List<Offset> positions = _touchPositions.values.toList(growable: false);
    _previousTouchDistance = (positions[0] - positions[1]).distance;
    _previousTouchFocalPoint = (positions[0] + positions[1]) / 2;
  }

  void _handlePointerSignal(PointerSignalEvent event){
    if(!_usesCustomZoom ||
        event is! PointerScrollEvent ||
        event.kind != PointerDeviceKind.mouse ||
        event.scrollDelta.dy == 0){
      return;
    }
    _cancelTimedAnimation();
    final double scaleChange = math.exp(
      -event.scrollDelta.dy / _wheelZoomFactor,
    );
    _zoomTargetBy(scaleChange, event.localPosition);
  }

  void _handlePointerPanZoomStart(PointerPanZoomStartEvent event){
    if(!_usesCustomZoom){
      return;
    }
    _beginInteraction();
    _panZoomScale = 1;
  }

  void _handlePointerPanZoomUpdate(PointerPanZoomUpdateEvent event){
    if(!_usesCustomZoom){
      return;
    }
    final double previousScale = _panZoomScale ?? 1;
    _panZoomScale = event.scale;
    if(previousScale <= 0 || !event.scale.isFinite || event.scale <= 0){
      return;
    }
    final double scaleChange = event.scale / previousScale;
    if((scaleChange - 1).abs() < 0.0001){
      return;
    }
    _zoomTargetBy(scaleChange, event.localPosition);
  }

  void _handlePointerPanZoomEnd(PointerPanZoomEndEvent event){
    _panZoomScale = null;
  }

  void _beginInteraction(){
    _stopTicker();
    _syncTargetFromValue();
  }

  void _cancelTimedAnimation(){
    if(_scaleToAnimation == null){
      return;
    }
    _stopTicker();
    _syncTargetFromValue();
  }

  void _zoomTargetBy(double scaleChange, Offset focalPoint){
    _transformTargetBy(scaleChange, focalPoint, focalPoint);
  }

  void _transformTargetBy(
    double scaleChange,
    Offset previousFocalPoint,
    Offset focalPoint,
  ){
    final Size? viewportSize = _viewportSize;
    if(viewportSize == null){
      return;
    }
    final double nextScale = clampDouble(
      _targetScale * scaleChange,
      _minScale,
      _maxScale,
    );
    final Offset scenePosition = Offset(
      (previousFocalPoint.dx - _targetTranslation.dx) / _targetScale,
      (previousFocalPoint.dy - _targetTranslation.dy) / _targetScale,
    );
    final Offset nextTranslation = _clampTranslation(
      viewportSize,
      nextScale,
      Offset(
        focalPoint.dx - scenePosition.dx * nextScale,
        focalPoint.dy - scenePosition.dy * nextScale,
      ),
    );

    _targetScale = nextScale;
    _targetTranslation = nextTranslation;

    final Ticker? ticker = _ticker;
    if(_duration == Duration.zero || ticker == null){
      _applyMatrix(nextScale, nextTranslation);
      return;
    }
    if(!ticker.isActive){
      _scaleToAnimation = null;
      _lastElapsed = null;
      ticker.start();
    }
  }

  Offset _clampTranslation(Size viewportSize, double scale, Offset translation){
    return Offset(
      clampDouble(
        translation.dx,
        viewportSize.width * (1 - scale),
        0,
      ),
      clampDouble(
        translation.dy,
        viewportSize.height * (1 - scale),
        0,
      ),
    );
  }

  void _onTick(Duration elapsed){
    final _ScaleToAnimation? scaleToAnimation = _scaleToAnimation;
    if(scaleToAnimation != null){
      final double progress = clampDouble(
        elapsed.inMicroseconds /
            math.max(scaleToAnimation.duration.inMicroseconds, 1),
        0,
        1,
      );
      final double curvedProgress = scaleToAnimation.curve.transform(progress);
      final double scale =
          scaleToAnimation.startScale +
          (scaleToAnimation.targetScale - scaleToAnimation.startScale) *
              curvedProgress;
      final Offset translation = Offset.lerp(
        scaleToAnimation.startTranslation,
        scaleToAnimation.targetTranslation,
        curvedProgress,
      )!;
      _applyMatrix(scale, translation);
      if(progress >= 1){
        _stopTicker();
      }
      return;
    }

    final double dt = _lastElapsed == null
        ? 1 / 60
        : (elapsed - _lastElapsed!).inMicroseconds / 1000000;
    _lastElapsed = elapsed;
    if(dt <= 0 || dt > 0.1){
      return;
    }

    final Matrix4 matrix = value;
    final double currentScale = matrix.getMaxScaleOnAxis();
    final Vector3 currentTranslationVector = matrix.getTranslation();
    final Offset currentTranslation = Offset(
      currentTranslationVector.x,
      currentTranslationVector.y,
    );
    final double scaleDistance = (_targetScale - currentScale).abs();
    final double translationDistance =
        (_targetTranslation - currentTranslation).distance;

    if(scaleDistance < _snapScaleThreshold &&
        translationDistance < _snapTranslationThreshold){
      _applyMatrix(_targetScale, _targetTranslation);
      _stopTicker();
      return;
    }

    final double durationSeconds =
        math.max(_duration.inMicroseconds / 1000000, 0.001);
    final double factor = 1 - math.exp(-_decayLogFactor / durationSeconds * dt);
    _applyMatrix(
      currentScale + (_targetScale - currentScale) * factor,
      Offset.lerp(currentTranslation, _targetTranslation, factor)!,
    );
  }

  void _applyMatrix(double scale, Offset translation){
    _applyingMatrix = true;
    try{
      value =
          Matrix4.diagonal3Values(scale, scale, 1)
            ..setTranslationRaw(translation.dx, translation.dy, 0);
    }finally{
      _applyingMatrix = false;
    }
  }

  void _stopTicker(){
    if(_ticker?.isActive ?? false){
      _ticker!.stop();
    }
    _scaleToAnimation = null;
    _lastElapsed = null;
  }

  @override
  void dispose(){
    removeListener(_handleValueChanged);
    _pendingScaleTo = null;
    _stopTicker();
    _ticker?.dispose();
    _ticker = null;
    _vsync = null;
    super.dispose();
  }
}

class _ScaleToAnimation{
  final double startScale;
  final double targetScale;
  final Offset startTranslation;
  final Offset targetTranslation;
  final Duration duration;
  final Curve curve;

  const _ScaleToAnimation({
    required this.startScale,
    required this.targetScale,
    required this.startTranslation,
    required this.targetTranslation,
    required this.duration,
    required this.curve,
  });
}

class _PendingScaleTo{
  final double scale;
  final Alignment? alignment;
  final Duration? duration;
  final Curve curve;

  const _PendingScaleTo({
    required this.scale,
    required this.alignment,
    required this.duration,
    required this.curve,
  });
}

/// An [InteractiveViewer] with smooth wheel, trackpad, and touch zooming.
class SilkyInteractiveViewer extends StatefulWidget{
  final SilkyInteractiveViewerController? controller;
  final Widget child;
  final Clip clipBehavior;
  final double minScale;
  final double maxScale;
  final double wheelZoomFactor;
  final Duration duration;
  final Alignment alignment;

  const SilkyInteractiveViewer({
    super.key,
    this.controller,
    required this.child,
    this.clipBehavior = Clip.hardEdge,
    this.minScale = 0.8,
    this.maxScale = 2.5,
    this.wheelZoomFactor = 400,
    this.duration = const Duration(milliseconds: 600),
    this.alignment = Alignment.center,
  });

  @override
  State<SilkyInteractiveViewer> createState() => _SilkyInteractiveViewerState();
}

class _SilkyInteractiveViewerState extends State<SilkyInteractiveViewer>
    with SingleTickerProviderStateMixin{

  late SilkyInteractiveViewerController _controller;
  late bool _ownsController;

  @override
  void initState(){
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SilkyInteractiveViewerController();
    _attachController();
  }

  @override
  void didUpdateWidget(covariant SilkyInteractiveViewer oldWidget){
    super.didUpdateWidget(oldWidget);
    final SilkyInteractiveViewerController? nextController = widget.controller;
    if(nextController != null && !identical(nextController, _controller)){
      _replaceController(nextController, ownsController: false);
    }else if(nextController == null && oldWidget.controller != null){
      _replaceController(SilkyInteractiveViewerController(), ownsController: true);
    }else{
      _configureController();
    }
  }

  void _attachController(){
    _controller._attach(
      vsync: this,
      minScale: widget.minScale,
      maxScale: widget.maxScale,
      wheelZoomFactor: widget.wheelZoomFactor,
      duration: widget.duration,
      alignment: widget.alignment,
    );
  }

  void _configureController(){
    _controller._configure(
      minScale: widget.minScale,
      maxScale: widget.maxScale,
      wheelZoomFactor: widget.wheelZoomFactor,
      duration: widget.duration,
      alignment: widget.alignment,
    );
  }

  void _replaceController(
    SilkyInteractiveViewerController controller, {
    required bool ownsController,
  }){
    _controller._detach(this);
    if(_ownsController){
      _controller.dispose();
    }
    _controller = controller;
    _ownsController = ownsController;
    _attachController();
  }

  @override
  Widget build(BuildContext context){
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints){
        _controller._setViewportSize(constraints.biggest);
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _controller._handlePointerDown,
          onPointerMove: _controller._handlePointerMove,
          onPointerUp: _controller._handlePointerUp,
          onPointerCancel: _controller._handlePointerUp,
          onPointerSignal: _controller._handlePointerSignal,
          onPointerPanZoomStart: _controller._handlePointerPanZoomStart,
          onPointerPanZoomUpdate: _controller._handlePointerPanZoomUpdate,
          onPointerPanZoomEnd: _controller._handlePointerPanZoomEnd,
          child: InteractiveViewer(
            transformationController: _controller,
            clipBehavior: widget.clipBehavior,
            minScale: widget.minScale,
            maxScale: widget.maxScale,
            scaleEnabled: !_controller._usesCustomZoom,
            child: widget.child,
          ),
        );
      },
    );
  }

  @override
  void dispose(){
    _controller._detach(this);
    if(_ownsController){
      _controller.dispose();
    }
    super.dispose();
  }
}
