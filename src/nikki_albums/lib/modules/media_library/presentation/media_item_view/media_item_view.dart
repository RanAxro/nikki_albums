
export "image_item_view.dart";
export "video_item_view.dart";
export "unsupported_item_view.dart";

import "image_item_view.dart";
import "video_item_view.dart";
import "unsupported_item_view.dart";
import "../../domain/item.dart";
import "../../domain/thumbnail.dart";
import "package:nikki_albums/ui/common/common.dart";
import "package:nikki_albums/utils/extension.dart";

import "package:flutter/widgets.dart";
import "dart:ui" as ui;

import "package:forui/forui.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:mime/mime.dart";


const double toolbarHeight = 40;

abstract class MediaItemView<T extends MediaItem> extends HookConsumerWidget{
  static MediaItemView<T> byExtension<T extends MediaItem>({
    Key? key,
    required T? item,
    String? heroTag,
    ui.Image? thumbnail,
    Widget? filmstrip,
  }){
    final String? mimeType = item.let<String?>((T item) => lookupMimeType(item.path));
    if(ImageThumbnail.supportedImageMimeType.contains(mimeType)){
      return ImageItemView<T>(
        item: item,
        heroTag: heroTag,
        thumbnail: thumbnail,
        filmstrip: filmstrip,
      );
    }
    if(VideoThumbnail.supportedVideoMimeType.contains(mimeType)){
      return VideoItemView<T>(
        item: item,
        heroTag: heroTag,
        thumbnail: thumbnail,
        filmstrip: filmstrip,
      );
    }

    return UnsupportedItemView<T>(
      item: item,
      heroTag: heroTag,
      thumbnail: thumbnail,
      filmstrip: filmstrip,
    );
  }


  final T? item;
  final String? heroTag;
  final ui.Image? thumbnail;
  final Widget? filmstrip;
  final Widget? Function(BuildContext context, double height)? toolbarBuilder;

  const MediaItemView({
    super.key,
    required this.item,
    this.heroTag,
    this.thumbnail,
    this.filmstrip,
    this.toolbarBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    if(item == null){
      return Text("null");
    }

    return buildView(context, ref, item!);
  }

  bool get useCover => false;

  Widget buildView(BuildContext context, WidgetRef ref, T item){
    return HookBuilder(
      builder: (BuildContext context){
        final SilkyInteractiveViewerController controller = useMemoized(
          SilkyInteractiveViewerController.new,
          <Object?>[item],
        );
        useEffect(() => controller.dispose, <Object?>[controller]);

        final Widget viewer = Stack(
          children: <Widget>[
            Positioned.fill(
              child: buildThumbnail(context, ref, item),
            ),
            if(useCover && item.coverPath != null)
              Positioned.fill(
                child: buildCover(context, ref, item),
              ),
            Positioned.fill(
              child: buildMedia(context, ref, item),
            ),
          ],
        );

        final Widget? toolbar = buildToolbar(context, ref, controller);

        return Column(
          spacing: 4,
          children: <Widget>[
            Expanded(
              child: SilkyInteractiveViewer(
                controller: controller,
                clipBehavior: Clip.none,
                minScale: 1,
                maxScale: 8,
                child: heroTag == null ? viewer : Hero(tag: heroTag!, child: viewer),
              ),
            ),

            ?filmstrip,

            if(toolbar != null)
              buildPanel(
                context: context,
                height: toolbarHeight,
                child: toolbar,
              ),
          ],
        );
      },
    );
  }

  Widget buildPanel({required BuildContext context, double? width, double? height, Widget? child}){
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: ColoredBox(
            color: context.theme.colors.muted.withValues(alpha: 0.5),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget? buildToolbar(BuildContext context, WidgetRef ref, SilkyInteractiveViewerController controller){
    return toolbarBuilder?.call(context, toolbarHeight);
  }

  Widget buildMedia(BuildContext context, WidgetRef ref, T item);

  Widget buildThumbnail(BuildContext context, WidgetRef ref, T item){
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

  Widget buildCover(BuildContext context, WidgetRef ref, T item){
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
