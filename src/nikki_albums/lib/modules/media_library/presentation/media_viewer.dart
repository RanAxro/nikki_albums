
import "media_item_view/media_item_view.dart";
import "../domain/item.dart";
import "../domain/media_viewer_controller.dart";
import "package:nikki_albums/modules/frame/presentation/header/header_windows.dart";
import "package:nikki_albums/utils/extension.dart";

import "package:flutter/widgets.dart";
import "dart:ui" as ui;

import "package:go_router/go_router.dart";
import "package:forui/forui.dart";


class MediaViewerRouteExtra<T extends MediaItem>{
  final MediaViewerController<T> controller;
  final String Function(MediaItem)? heroTag;
  final ui.Image? Function(MediaItem)? thumbnail;

  const MediaViewerRouteExtra({
    required this.controller,
    this.heroTag,
    this.thumbnail,
  });
}

class MediaViewer<T extends MediaItem> extends StatelessWidget{
  final MediaViewerController<T> controller;
  final String Function(T)? heroTag;
  final ui.Image? Function(T)? thumbnail;

  const MediaViewer({
    super.key,
    required this.controller,
    this.heroTag,
    this.thumbnail,
  });

  factory byRouteExtra(MediaViewerRouteExtra<T> extra){
    return MediaViewer<T>(
      controller: extra.controller,
      heroTag: extra.heroTag,
      thumbnail: extra.thumbnail,
    );
  }

  @override
  Widget build(BuildContext context){
    return ColoredBox(
      color: context.theme.colors.background,
      child: Stack(
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTap: (){
              context.pop();
            },
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, Widget? child){
                return MediaItemView.byExtension(
                  item: controller.currentItem,
                  heroTag: controller.currentItem.let<String?>((T item) => heroTag?.call(item)),
                  thumbnail: controller.currentItem.let<ui.Image?>((T item) => thumbnail?.call(item)),
                );
              },
            ),
          ),

          // Positioned(
          //   left: 0,
          //   top: 0,
          //   bottom: 0,
          //   width: 60,
          //   child: HookBuilder(
          //     builder: (BuildContext context){
          //       final ValueNotifier<bool> hovered = useState(false);
          //       return MouseRegion(
          //         onEnter: (_){
          //           hovered.value = true;
          //         },
          //         onExit: (_){
          //           hovered.value = false;
          //         },
          //         onHover: (_){
          //           hovered.value = true;
          //         },
          //         child: GestureDetector(
          //           onTap: (){
          //             controller.previous();
          //           },
          //           child: AnimatedOpacity(
          //             opacity: hovered.value ? 1 : 0,
          //             duration: const Duration(milliseconds: 100),
          //             child: ClipRect(
          //               child: BackdropFilter(
          //                 filter: .blur(sigmaX: 10, sigmaY: 10),
          //                 child: Center(
          //                   child: Icon(FLucideIcons.arrowLeft),
          //                 ),
          //               ),
          //             ),
          //           ),
          //         ),
          //       );
          //     },
          //   ),
          // ),
          //
          // Positioned(
          //   top: 0,
          //   right: 0,
          //   bottom: 0,
          //   width: 60,
          //   child: HookBuilder(
          //     builder: (BuildContext context){
          //       final ValueNotifier<bool> hovered = useState(false);
          //       return MouseRegion(
          //         onEnter: (_){
          //           hovered.value = true;
          //         },
          //         onExit: (_){
          //           hovered.value = false;
          //         },
          //         onHover: (_){
          //           hovered.value = true;
          //         },
          //         child: GestureDetector(
          //           onTap: (){
          //             controller.next();
          //           },
          //           child: AnimatedOpacity(
          //             opacity: hovered.value ? 1 : 0,
          //             duration: const Duration(milliseconds: 100),
          //             child: ClipRect(
          //               child: BackdropFilter(
          //                 filter: .blur(sigmaX: 10, sigmaY: 10),
          //                 child: Center(
          //                   child: Icon(FLucideIcons.arrowRight),
          //                 ),
          //               ),
          //             ),
          //           ),
          //         ),
          //       );
          //     },
          //   ),
          // ),
        ],
      ),
    );
  }
}

class MediaViewerWindow<T extends MediaItem> extends StatelessWidget{
  final MediaViewerController<T> controller;
  final String Function(T)? heroTag;
  final ui.Image? Function(T)? thumbnail;

  const MediaViewerWindow({
    super.key,
    required this.controller,
    this.heroTag,
    this.thumbnail,
  });

  factory byRouteExtra(MediaViewerRouteExtra<T> extra){
    return MediaViewerWindow<T>(
      controller: extra.controller,
      heroTag: extra.heroTag,
      thumbnail: extra.thumbnail,
    );
  }

  @override
  Widget build(BuildContext context){
    return Stack(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: titleBarHeight),
          child: MediaViewer<T>(
            controller: controller,
            heroTag: heroTag,
            thumbnail: thumbnail,
          ),
        ),

        Positioned(
          left: 0,
          top: 0,
          right: 0,
          height: titleBarHeight,
          child: ClipRect(
            child: BackdropFilter(
              filter: .blur(sigmaX: 10, sigmaY: 10),
              child: const SizedBox.expand(),
            ),
          ),
        ),

        Builder(
          builder: (BuildContext context){
            return ColoredBox(
              color: context.theme.colors.muted.withValues(alpha: 0.5),
              child: WindowsTitleBar(
                logo: false,
                topButton: false,
                prefix: <Widget>[
                  const SizedBox(width: 6),
                  FButton(
                    onPress: (){
                      Navigator.of(context).pop();
                    },
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.arrowLeft),
                    child: Text("返回"),
                  ),
                  FButton(
                    onPress: (){},
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.rotate3D),
                    child: Text("旋转"),
                  ),
                  FButton(
                    onPress: (){},
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.share),
                    child: Text("分享"),
                  ),
                ],
              ),
            );
          },
        ),

      ],
    );
  }
}
