import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:nikki_albums/ui/common/common.dart";
import "package:vector_math/vector_math_64.dart";

void main(){
  testWidgets("scaleTo clamps scale and preserves the configured alignment", (
    WidgetTester tester,
  ) async{
    final SilkyInteractiveViewerController controller =
        SilkyInteractiveViewerController();

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: SilkyInteractiveViewer(
              controller: controller,
              minScale: 1,
              maxScale: 4,
              alignment: Alignment.center,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );

    controller.scaleTo(10, duration: const Duration(milliseconds: 100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(controller.value.getMaxScaleOnAxis(), closeTo(4, 0.0001));
    final Vector3 translation = controller.value.getTranslation();
    expect(translation.x, closeTo(-300, 0.1));
    expect(translation.y, closeTo(-150, 0.1));

    controller.reset(duration: const Duration(milliseconds: 100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
    expect(controller.value.getMaxScaleOnAxis(), lessThan(4));
    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.value, equals(Matrix4.identity()));

    controller.scaleTo(
      2,
      alignment: Alignment.topLeft,
      duration: const Duration(milliseconds: 100),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(controller.value.getMaxScaleOnAxis(), closeTo(2, 0.0001));
    final Vector3 topLeftTranslation = controller.value.getTranslation();
    expect(topLeftTranslation.x, closeTo(0, 0.1));
    expect(topLeftTranslation.y, closeTo(0, 0.1));

    controller.reset(duration: Duration.zero);
    expect(controller.value, equals(Matrix4.identity()));

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
