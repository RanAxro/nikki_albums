
import "media_item_view/media_item_view.dart";
import "../domain/item.dart";
import "../domain/media_viewer_controller.dart";
import "package:nikki_albums/modules/frame/presentation/header/header_windows.dart";
import "package:nikki_albums/ui/common/common.dart";
import "package:nikki_albums/utils/extension.dart";

import "package:flutter/widgets.dart";
import "dart:ui" as ui;
import "dart:io";

import "package:go_router/go_router.dart";
import "package:forui/forui.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:silky_scroll/silky_scroll.dart";


const double toolbarHeight = 40;
const double subToolbarHeight = 36;

const FilmstripStyle defaultFilmstripStyle = FilmstripStyle(
  height: 80,
  aspectRadio: 3 / 2,
  gap: 4,
);

class FilmstripStyle{
  final double height;
  final double aspectRadio;
  final double gap;
  final double width;
  final double stride;

  const FilmstripStyle({
    required this.height,
    required this.aspectRadio,
    required this.gap,
  }) :
    width = height * aspectRadio,
    stride = height * aspectRadio + gap;
}

class MediaViewerRouteExtra<T extends MediaItem>{
  final FilmstripStyle filmstripStyle;
  final MediaViewerController<T> controller;
  final String Function(MediaItem)? heroTag;
  final ui.Image? Function(MediaItem)? thumbnail;

  const MediaViewerRouteExtra({
    this.filmstripStyle = defaultFilmstripStyle,
    required this.controller,
    this.heroTag,
    this.thumbnail,
  });
}

class MediaViewer<T extends MediaItem> extends HookWidget{
  final FilmstripStyle filmstripStyle;
  final MediaViewerController<T> controller;
  final String Function(T)? heroTag;
  final ui.Image? Function(T)? thumbnail;

  const MediaViewer({
    super.key,
    this.filmstripStyle = defaultFilmstripStyle,
    required this.controller,
    this.heroTag,
    this.thumbnail,
  });

  factory byRouteExtra(MediaViewerRouteExtra<T> extra){
    return MediaViewer<T>(
      filmstripStyle: extra.filmstripStyle,
      controller: extra.controller,
      heroTag: extra.heroTag,
      thumbnail: extra.thumbnail,
    );
  }

  @override
  Widget build(BuildContext context){
    final ValueNotifier<MediaDisplayablePanel> panelValue = useValueNotifier(MediaDisplayablePanel.defaultByExtension(controller.currentItem));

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
                panelValue.value = MediaDisplayablePanel.defaultByExtension(controller.currentItem);

                return ValueListenableBuilder<MediaDisplayablePanel>(
                  valueListenable: panelValue,
                  builder: (BuildContext context, MediaDisplayablePanel panel, Widget? child){
                    final Widget? subToolbar = panel.subToolbar?.call(26);

                    return Column(
                      spacing: 4,
                      children: <Widget>[
                        Expanded(child: child!),

                        MediaFilmstrip<T>(
                          style: filmstripStyle,
                          items: controller.libraryController.items,
                          selected: controller.currentItem,
                          onChange: controller.tryGotoItem,
                        ),

                        ?subToolbar.let((Widget widget) => Padding(
                          padding: const .symmetric(horizontal: 8),
                          child: ClipRRect(
                            borderRadius: .circular(0.25 * subToolbarHeight),
                            child: _Panel(
                              height: subToolbarHeight,
                              child: widget,
                            ),
                          ),
                        )),

                        _Panel(
                          height: toolbarHeight,
                          child: Row(
                            children: [

                            ],
                          ),
                        ),
                      ],
                    );
                  },
                  child: MediaItemView.byExtension(
                    item: controller.currentItem,
                    heroTag: controller.currentItem.let<String?>((T item) => heroTag?.call(item)),
                    thumbnail: controller.currentItem.let<ui.Image?>((T item) => thumbnail?.call(item)),
                    onDisplayPanel: (MediaDisplayablePanel panel){
                      WidgetsBinding.instance.addPostFrameCallback((_){
                        panelValue.value = panel;
                      });
                    }
                  ),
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
                    onPress: Navigator.of(context).pop,
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.arrowLeft),
                    child: Text("返回"),
                  ),
                  FButton(
                    onPress: () {},
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.share),
                    child: Text("分享"),
                  ),
                  FButton(
                    onPress: () {},
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.save),
                    child: Text("另存为"),
                  ),
                  FButton(
                    onPress: () {},
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.copy),
                    child: Text("复制"),
                  ),
                  FButton(
                    onPress: (){},
                    variant: .ghost,
                    prefix: Icon(FLucideIcons.delete),
                    child: Text("删除"),
                  ),
                ],
                suffix: <Widget>[
                  ListenableBuilder(
                    listenable: controller,
                    builder: (BuildContext context, Widget? child){
                      if(controller.currentItem == null){
                        return const SizedBox();
                      }
                      return FutureBuilder<FileSystemEntity>(
                        future: controller.currentItem!.native(),
                        builder: (BuildContext context, AsyncSnapshot<FileSystemEntity> snapshot){
                          if(!snapshot.hasData){
                            return const SizedBox();
                          }
                          return FileOpenPopoverMenu(
                            path: snapshot.data!.path,
                            builder: (BuildContext context, FPopoverController controller, Widget? child){
                              return FButton(
                                onPress: (){
                                  controller.toggle();
                                },
                                variant: .ghost,
                                suffix: Icon(FLucideIcons.chevronDown),
                                child: Text("打开方式"),
                              );
                            },
                          );
                        },
                      );
                    },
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

class MediaFilmstrip<T extends MediaItem> extends HookWidget{
  final FilmstripStyle style;
  final List<T> items;
  final T? selected;
  final bool canDeselect;
  final void Function(T? item)? onChange;

  const MediaFilmstrip({
    super.key,
    this.style = defaultFilmstripStyle,
    required this.items,
    required this.selected,
    this.canDeselect = false,
    this.onChange,
  });

  @override
  Widget build(BuildContext context){
    final ScrollController filmstripScrollController = useMemoized(ScrollController.new);
    useEffect(() => filmstripScrollController.dispose, <Object?>[filmstripScrollController]);

    final ValueNotifier<bool> hasPositionedInitially = useState(false);
    void centerCurrentItem(){
      WidgetsBinding.instance.addPostFrameCallback((_){
        if(!context.mounted || !filmstripScrollController.hasClients){
          return;
        }

        if(selected == null){
          return;
        }
        final int index = items.indexOf(selected!);
        if(index < 0){
          return;
        }

        final ScrollPosition position = filmstripScrollController.position;
        final double target = (index * style.stride)
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();

        if(!hasPositionedInitially.value){
          hasPositionedInitially.value = true;
          filmstripScrollController.jumpTo(target);
          return;
        }

        filmstripScrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      });
    }

    centerCurrentItem();


    return SizedBox(
      height: style.height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints){
          final double sidePadding = (constraints.maxWidth - style.width) / 2;
          final Widget separator = SizedBox(width: style.gap);

          return SilkyListView.separated(
            controller: filmstripScrollController,
            padding: EdgeInsets.symmetric(horizontal: sidePadding > 0 ? sidePadding : 0),
            silkyScrollDuration: const Duration(milliseconds: 600),
            scrollSpeed: 1.5,
            scrollDirection: Axis.horizontal,
            mouseWheelVerticalDeltaBehavior: .always,
            itemCount: items.length,
            separatorBuilder: (_, _) => separator,
            itemBuilder: (BuildContext context, int index){
              final T item = items[index];

              return GestureDetector(
                onTap: (){
                  if(item == selected){
                    if(canDeselect){
                      onChange?.call(null);
                    }
                    return;
                  }
                  onChange?.call(item);
                },
                child: AspectRatio(
                  aspectRatio: style.aspectRadio,
                  child: FutureBuilder<ui.Image>(
                    future: item.getThumbnail(targetWidth: 720),
                    builder: (BuildContext context, AsyncSnapshot<ui.Image> snapshot){
                      Widget child = nil;
                      if(snapshot.hasData){
                        child = RawImage(
                          image: snapshot.data!,
                          fit: BoxFit.cover,
                        );
                      }

                      if(item == selected){
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: context.theme.colors.primary,
                              width: 2.5,
                            ),
                            borderRadius: const .all(.circular(4)),
                            color: context.theme.colors.background,
                          ),
                          child: Padding(
                            padding: const .all(5),
                            child: child,
                          ),
                        );
                      }
                      return Padding(
                        padding: const .symmetric(vertical: 4),
                        child: child,
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Panel extends StatelessWidget{
  final double? width;
  final double? height;
  final Widget? child;

  const _Panel({
    super.key,
    this.width,
    this.height,
    this.child,
  });

  @override
  Widget build(BuildContext context){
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
}
