
import "package:flutter/widgets.dart";
import "dart:ui";

import "package:silky_scroll/silky_scroll.dart";


class AppSilkyScroll extends StatelessWidget{
  final Widget Function(BuildContext context, ScrollController controller, ScrollPhysics physics, PointerDeviceKind? pointerDeviceKind) builder;

  const AppSilkyScroll({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context){
    return SilkyScroll.fromConfig(
      config: SilkyScrollConfig(
        silkyScrollDuration: const Duration(milliseconds: 600),
      ),
      builder: builder,
    );
  }
}