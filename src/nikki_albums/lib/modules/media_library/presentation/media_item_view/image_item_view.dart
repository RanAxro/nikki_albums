
import "media_item_view.dart";
import "../../domain/item.dart";
import "package:nikki_albums/ui/common/common.dart";

import "package:flutter/widgets.dart";
import "dart:typed_data";

import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:forui/forui.dart";


const MediaDisplayablePanel defaultImageDisplayablePanel = MediaDisplayablePanel();

class ImageItemView<T extends MediaItem> extends MediaItemView<T>{
  const ImageItemView({
    super.key,
    required super.item,
    super.heroTag,
    super.thumbnail,
    super.onDisplayPanel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    final SilkyInteractiveViewerController controller = useMemoized(
      SilkyInteractiveViewerController.new,
      <Object?>[item],
    );
    useEffect(() => controller.dispose, <Object?>[controller]);

    onDisplayPanel?.call(MediaDisplayablePanel(
      toolbarLeft: (double height){
        return <Widget>[
          FButton(
            onPress: (){
              controller.reset();
            },
            variant: .ghost,
            child: Icon(FLucideIcons.timerReset),
          ),
        ];
      },
    ));

    return SilkyInteractiveViewer(
      controller: controller,
      clipBehavior: Clip.none,
      minScale: 1,
      maxScale: 8,
      child: buildView(context, ref),
    );
  }

  @override
  Widget buildMedia(BuildContext context, WidgetRef ref){
    return FutureBuilder<Uint8List>(
      future: item.getMediaBytes(),
      builder: (BuildContext context, AsyncSnapshot<Uint8List> snapshot){
        if(snapshot.data != null){
          return Positioned.fill(
            child: Image.memory(snapshot.data!, fit: BoxFit.contain),
          );
        }
        return nil;
      },
    );
  }
}
