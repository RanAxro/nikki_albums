
import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/widgets.dart";
import "package:vector_math/vector_math_64.dart";
import "dart:math" as math;


/// An [InteractiveViewer] with exponentially smoothed mouse-wheel zooming.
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

  bool get _usesSmoothMouseWheel{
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
    if(!_usesSmoothMouseWheel || event.kind != PointerDeviceKind.mouse){
      return;
    }
    _stopTicker();
    _syncTargetFromController();
  }

  void _onPointerSignal(PointerSignalEvent event){
    if(!_usesSmoothMouseWheel ||
        event is! PointerScrollEvent ||
        event.kind != PointerDeviceKind.mouse ||
        event.scrollDelta.dy == 0){
      return;
    }

    final Size? viewportSize = context.size;
    if(viewportSize == null){
      return;
    }

    final double nextScale = clampDouble(
      _targetScale * math.exp(-event.scrollDelta.dy / widget.wheelZoomFactor),
      widget.minScale,
      widget.maxScale,
    );
    final Offset localPosition = event.localPosition;
    final Offset scenePosition = Offset(
      (localPosition.dx - _targetTranslation.dx) / _targetScale,
      (localPosition.dy - _targetTranslation.dy) / _targetScale,
    );
    final Offset nextTranslation = Offset(
      clampDouble(
        localPosition.dx - scenePosition.dx * nextScale,
        viewportSize.width * (1 - nextScale),
        0,
      ),
      clampDouble(
        localPosition.dy - scenePosition.dy * nextScale,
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
      onPointerSignal: _onPointerSignal,
      child: InteractiveViewer(
        transformationController: _controller,
        clipBehavior: widget.clipBehavior,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        scaleEnabled: !_usesSmoothMouseWheel,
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
