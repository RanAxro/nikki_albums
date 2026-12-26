
import "../../domain/item.dart";
import "package:nikki_albums/ui/common/common.dart";

import "package:flutter/widgets.dart";
import "dart:ui" as ui;


class NoItemView extends StatelessWidget{
  final String? heroTag;
  final ui.Image? thumbnail;

  const NoItemView({
    super.key,
    this.heroTag,
    this.thumbnail,
  });

  @override
  Widget build(BuildContext context){
    return nil;
  }
}
