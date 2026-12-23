
import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/widgets.dart";
import "package:vector_math/vector_math_64.dart";
import "dart:math" as math;


/// An [InteractiveViewer] with exponentially smoothed wheel and trackpad zooming.
class SilkyInteractiveViewer extends StatefulWidget{
  final TransformationController? transformationController;
  final Widget child;
  final Clip clipBehavior;
  final double minScale;
  final double maxScale;
  final double wheelZoomFactor;
  final Duration duration;

  const SilkyInteractiveViewer({
    super.key,
    this.transformationController,
    required this.child,
    this.clipBehavior = Clip.hardEdge,
    this.minScale = 0.8,
    this.maxScale = 2.5,
    this.wheelZoomFactor = 400,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  State<SilkyInteractiveViewer> createState() => _SilkyInteractiveViewerState();
}

class _SilkyInteractiveViewerState extends State<SilkyInteractiveViewer> with SingleTickerProviderStateMixin{
  static const double _decayLogFactor = 12;
  static const double _snapScaleThreshold = 0.0001;
  static const double _snapTranslationThreshold = 0.05;

  late final Ticker _ticker;
  late TransformationController _controller;
  late bool _ownsController;
  Duration? _lastElapsed;
  bool _applyingMatrix = false;
  late double _targetScale;
  late Offset _targetTranslation;
  double? _panZoomScale;
  final Map<int, Offset> _touchPositions = <int, Offset>{};
  double? _previousTouchDistance;
  Offset? _previousTouchFocalPoint;

  bool get _usesCustomZoom{
    return switch(defaultTargetPlatform){
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };
  }

  @override
  void initState(){
    super.initState();
    _ticker = createTicker(_onTick);
    _ownsController = widget.transformationController == null;
    _controller = widget.transformationController ?? TransformationController();
    _attachController();
  }

  @override
  void didUpdateWidget(covariant SilkyInteractiveViewer oldWidget){
    super.didUpdateWidget(oldWidget);
    final TransformationController? nextController = widget.transformationController;
    if(nextController != null){
      if(!identical(nextController, _controller)){
        _replaceController(nextController, ownsController: false);
      }
    }else if(oldWidget.transformationController != null){
      _replaceController(TransformationController(), ownsController: true);
    }
  }

  void _attachController(){
    _controller.addListener(_onControllerChanged);
    _stopTicker();
    _syncTargetFromController();
  }

  void _replaceController(
    TransformationController controller, {
    required bool ownsController,
  }){
    _controller.removeListener(_onControllerChanged);
    _stopTicker();
    if(_ownsController){
      _controller.dispose();
    }
    _controller = controller;
    _ownsController = ownsController;
    _attachController();
  }

  void _onControllerChanged(){
    if(_applyingMatrix){
      return;
    }
    _stopTicker();
    _syncTargetFromController();
  }

  void _syncTargetFromController(){
    final Matrix4 matrix = _controller.value;
    _targetScale = matrix.getMaxScaleOnAxis();
    final Vector3 translation = matrix.getTranslation();
    _targetTranslation = Offset(translation.x, translation.y);
  }

  void _onPointerDown(PointerDownEvent event){
    if(!_usesCustomZoom){
      return;
    }
    if(event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.touch){
      _stopTicker();
      _syncTargetFromController();
    }
    if(event.kind == PointerDeviceKind.touch){
      _touchPositions[event.pointer] = event.localPosition;
      _updateTouchBaseline();
    }
  }

  void _onPointerMove(PointerMoveEvent event){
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

  void _onPointerUp(PointerEvent event){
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

  void _onPointerSignal(PointerSignalEvent event){
    if(!_usesCustomZoom ||
        event is! PointerScrollEvent ||
        event.kind != PointerDeviceKind.mouse ||
        event.scrollDelta.dy == 0){
      return;
    }

    final double scaleChange = math.exp(
      -event.scrollDelta.dy / widget.wheelZoomFactor,
    );
    _zoomTargetBy(scaleChange, event.localPosition);
  }

  void _onPointerPanZoomStart(PointerPanZoomStartEvent event){
    if(!_usesCustomZoom){
      return;
    }
    _panZoomScale = 1;
  }

  void _onPointerPanZoomUpdate(PointerPanZoomUpdateEvent event){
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

  void _onPointerPanZoomEnd(PointerPanZoomEndEvent event){
    _panZoomScale = null;
  }

  void _zoomTargetBy(double scaleChange, Offset focalPoint){
    _transformTargetBy(scaleChange, focalPoint, focalPoint);
  }

  void _transformTargetBy(
    double scaleChange,
    Offset previousFocalPoint,
    Offset focalPoint,
  ){
    final Size? viewportSize = context.size;
    if(viewportSize == null){
      return;
    }
    final double nextScale = clampDouble(
      _targetScale * scaleChange,
      widget.minScale,
      widget.maxScale,
    );
    final Offset scenePosition = Offset(
      (previousFocalPoint.dx - _targetTranslation.dx) / _targetScale,
      (previousFocalPoint.dy - _targetTranslation.dy) / _targetScale,
    );
    final Offset nextTranslation = Offset(
      clampDouble(
        focalPoint.dx - scenePosition.dx * nextScale,
        viewportSize.width * (1 - nextScale),
        0,
      ),
      clampDouble(
        focalPoint.dy - scenePosition.dy * nextScale,
        viewportSize.height * (1 - nextScale),
        0,
      ),
    );

    _targetScale = nextScale;
    _targetTranslation = nextTranslation;

    if(widget.duration == Duration.zero){
      _applyMatrix(nextScale, nextTranslation);
      return;
    }
    if(!_ticker.isActive){
      _lastElapsed = null;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed){
    if(!mounted){
      _stopTicker();
      return;
    }

    final double dt = _lastElapsed == null
        ? 1 / 60
        : (elapsed - _lastElapsed!).inMicroseconds / 1000000;
    _lastElapsed = elapsed;
    if(dt <= 0 || dt > 0.1){
      return;
    }

    final Matrix4 matrix = _controller.value;
    final double currentScale = matrix.getMaxScaleOnAxis();
    final Vector3 currentTranslationVector = matrix.getTranslation();
    final Offset currentTranslation = Offset(
      currentTranslationVector.x,
      currentTranslationVector.y,
    );
    final double scaleDistance = (_targetScale - currentScale).abs();
    final double translationDistance = (_targetTranslation - currentTranslation).distance;

    if(scaleDistance < _snapScaleThreshold &&
        translationDistance < _snapTranslationThreshold){
      _applyMatrix(_targetScale, _targetTranslation);
      _stopTicker();
      return;
    }

    final double durationSeconds =
        math.max(widget.duration.inMicroseconds / 1000000, 0.001);
    final double factor = 1 - math.exp(-_decayLogFactor / durationSeconds * dt);
    _applyMatrix(
      currentScale + (_targetScale - currentScale) * factor,
      Offset.lerp(currentTranslation, _targetTranslation, factor)!,
    );
  }

  void _applyMatrix(double scale, Offset translation){
    _applyingMatrix = true;
    _controller.value =
        Matrix4.diagonal3Values(scale, scale, 1)
          ..setTranslationRaw(translation.dx, translation.dy, 0);
    _applyingMatrix = false;
  }

  void _stopTicker(){
    if(_ticker.isActive){
      _ticker.stop();
    }
    _lastElapsed = null;
  }

  @override
  Widget build(BuildContext context){
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      onPointerSignal: _onPointerSignal,
      onPointerPanZoomStart: _onPointerPanZoomStart,
      onPointerPanZoomUpdate: _onPointerPanZoomUpdate,
      onPointerPanZoomEnd: _onPointerPanZoomEnd,
      child: InteractiveViewer(
        transformationController: _controller,
        clipBehavior: widget.clipBehavior,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        scaleEnabled: !_usesCustomZoom,
        child: widget.child,
      ),
    );
  }

  @override
  void dispose(){
    _controller.removeListener(_onControllerChanged);
    if(_ownsController){
      _controller.dispose();
    }
    _ticker.dispose();
    super.dispose();
  }
}
