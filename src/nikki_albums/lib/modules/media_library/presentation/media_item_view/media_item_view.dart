
export "image_item_view.dart";
export "video_item_view.dart";
export "unsupported_item_view.dart";

import "image_item_view.dart";
import "video_item_view.dart";
import "unsupported_item_view.dart";
import "no_item_view.dart";
import "../../domain/item.dart";
import "../../domain/thumbnail.dart";
import "package:nikki_albums/ui/common/common.dart";
import "package:nikki_albums/utils/extension.dart";

import "package:flutter/widgets.dart";
import "dart:ui" as ui;

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:mime/mime.dart";


const double toolbarHeight = 40;

class MediaDisplayablePanel{
  static MediaDisplayablePanel defaultByExtension<T extends MediaItem>(T? item){
    final String? mimeType = item.let<String?>((MediaItem item) => lookupMimeType(item.path));
    if(ImageThumbnail.supportedImageMimeType.contains(mimeType)){
      return defaultImageDisplayablePanel;
    }
    if(VideoThumbnail.supportedVideoMimeType.contains(mimeType)){
      return defaultVideoDisplayablePanel;
    }
    return const MediaDisplayablePanel();
  }

  final List<Widget> Function(double height)? toolbarLeft;
  final List<Widget> Function(double height)? toolbarCenter;
  final List<Widget> Function(double height)? toolbarRight;
  final Widget Function(double height)? subToolbar;
  final Widget Function(double width, double height)? sidebar;

  const MediaDisplayablePanel({
    this.toolbarLeft,
    this.toolbarCenter,
    this.toolbarRight,
    this.subToolbar,
    this.sidebar,
  });
}

abstract class MediaItemView<T extends MediaItem> extends HookConsumerWidget{
  static Widget byExtension<T extends MediaItem>({
    Key? key,
    required T? item,
    String? heroTag,
    ui.Image? thumbnail,
    void Function(MediaDisplayablePanel panel)? onDisplayPanel,
  }){
    if(item == null){
      return NoItemView();
    }

    final String? mimeType = lookupMimeType(item.path);
    if(ImageThumbnail.supportedImageMimeType.contains(mimeType)){
      return ImageItemView<T>(
        item: item,
        heroTag: heroTag,
        thumbnail: thumbnail,
        onDisplayPanel: onDisplayPanel,
      );
    }
    if(VideoThumbnail.supportedVideoMimeType.contains(mimeType)){
      return VideoItemView<T>(
        item: item,
        heroTag: heroTag,
        thumbnail: thumbnail,
        onDisplayPanel: onDisplayPanel,
      );
    }

    return UnsupportedItemView<T>(
      item: item,
      heroTag: heroTag,
      thumbnail: thumbnail,
      onDisplayPanel: onDisplayPanel,
    );
  }


  final T item;
  final String? heroTag;
  final ui.Image? thumbnail;
  final void Function(MediaDisplayablePanel panel)? onDisplayPanel;

  const MediaItemView({
    super.key,
    required this.item,
    this.heroTag,
    this.thumbnail,
    this.onDisplayPanel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return buildView(context, ref);
  }

  bool get useCover => false;

  Widget buildView(BuildContext context, WidgetRef ref){
    final Widget child = Stack(
      children: <Widget>[
        Positioned.fill(
          child: buildThumbnail(context, ref),
        ),
        if(useCover && item.coverPath != null)
          Positioned.fill(
            child: buildCover(context, ref),
          ),
        Positioned.fill(
          child: buildMedia(context, ref),
        ),
      ],
    );

    return heroTag == null ? child : Hero(tag: heroTag!, child: child);
  }

  Widget buildMedia(BuildContext context, WidgetRef ref);

  Widget buildThumbnail(BuildContext context, WidgetRef ref){
    if(thumbnail != null){
      return RawImage(image: thumbnail, fit: BoxFit.contain);
    }
    return FutureBuilder<ui.Image>(
      future: item.getThumbnail(targetWidth: 720),
      builder: (BuildContext context, AsyncSnapshot<ui.Image> snapshot){
        if(snapshot.hasData){
          return RawImage(image: snapshot.data!, fit: BoxFit.contain);
        }
        return nil;
      },
    );
  }

  Widget buildCover(BuildContext context, WidgetRef ref){
    return FutureBuilder<ui.Image?>(
      future: item.getCover(),
      builder: (BuildContext context, AsyncSnapshot<ui.Image?> snapshot){
        if(snapshot.hasData){
          return RawImage(image: snapshot.data!, fit: BoxFit.contain);
        }
        return nil;
      },
    );
  }
}
