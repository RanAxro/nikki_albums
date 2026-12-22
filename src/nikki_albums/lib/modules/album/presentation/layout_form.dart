
import "package:nikki_albums/base/app_state.dart";
import "package:nikki_albums/gen/app_icons.dart";
import "package:nikki_albums/gen/locale_keys.dart";
import "package:nikki_albums/gen/rust/config/album.dart";

import "package:flutter/widgets.dart";

import "package:easy_localization/easy_localization.dart";
import "package:forui/forui.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";


class AlbumLayoutForm extends HookConsumerWidget{
  const AlbumLayoutForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref){
    final AlbumSliverType sliver = ref.watch(appStateProvider.select((AppState s) => s.albumSliver));
    final AlbumGridOrientation gridOrientation = ref.watch(appStateProvider.select((AppState s) => s.albumGridOrientation));
    final AlbumGridAspectRatio gridAspectRatio = ref.watch(appStateProvider.select((AppState s) => s.albumGridAspectRatio));
    final AlbumDensity density = ref.watch(appStateProvider.select((AppState s) => s.albumDensity));

    return Padding(
      padding: const .only(left: 20, top: 14, right: 20, bottom: 20),
      child: SizedBox(
        // width: 288,
        child: Column(
          spacing: 8,
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: <Widget>[
            Text(context.tr(LocaleKeys.album_layout_form_layout)),
            Row(
              spacing: 8,
              children: <Widget>[
                FButton(
                  variant: sliver == AlbumSliverType.grid ? FButtonVariant.primary : FButtonVariant.outline,
                  selected: sliver == AlbumSliverType.grid,
                  onPress: (){
                    ref.read(appStateProvider.notifier).setAppStateWith(albumSliver: AlbumSliverType.grid);
                  },
                  child: Column(
                    spacing: 4,
                    children: <Widget>[
                      Icon(AppIcons.grid),
                      Text(context.tr(LocaleKeys.album_layout_form_layout_grid)),
                    ],
                  ),
                ),
                FButton(
                  variant: sliver == AlbumSliverType.waterfallFlow ? FButtonVariant.primary : FButtonVariant.outline,
                  selected: sliver == AlbumSliverType.waterfallFlow,
                  onPress: (){
                    ref.read(appStateProvider.notifier).setAppStateWith(albumSliver: AlbumSliverType.waterfallFlow);
                  },
                  child: Column(
                    spacing: 4,
                    children: <Widget>[
                      Icon(AppIcons.waterfallFlow),
                      Text(context.tr(LocaleKeys.album_layout_form_layout_waterfall_flow)),
                    ],
                  ),
                ),
              ],
            ),
            FDivider(style: .delta(width: 2), axis: .vertical),

            if(sliver == AlbumSliverType.grid)
              Row(
                spacing: 8,
                children: <Widget>[
                  Text(context.tr(LocaleKeys.album_layout_form_grid_aspect_ratio)),
                  FButton(
                    variant: FButtonVariant.secondary,
                    onPress: (){
                      if(gridOrientation == AlbumGridOrientation.landscape){
                        ref.read(appStateProvider.notifier).setAppStateWith(albumGridOrientation: AlbumGridOrientation.portrait);
                      }else{
                        ref.read(appStateProvider.notifier).setAppStateWith(albumGridOrientation: AlbumGridOrientation.landscape);
                      }
                    },
                    prefix: Icon(gridOrientation == AlbumGridOrientation.landscape
                      ? AppIcons.grid916
                      : AppIcons.grid169),
                    child: Text(gridOrientation == AlbumGridOrientation.landscape
                      ? context.tr(LocaleKeys.album_layout_form_grid_orientation_portrait)
                      : context.tr(LocaleKeys.album_layout_form_grid_orientation_landscape)
                    ),
                  ),
                ],
              ),
            if(sliver == AlbumSliverType.grid)
              Row(
                spacing: 8,
                children: <Widget>[
                  FButton(
                    variant: gridAspectRatio == AlbumGridAspectRatio.grid11 ? FButtonVariant.primary : FButtonVariant.outline,
                    selected: gridAspectRatio == AlbumGridAspectRatio.grid11,
                    onPress: (){
                      ref.read(appStateProvider.notifier).setAppStateWith(albumGridAspectRatio: AlbumGridAspectRatio.grid11);
                    },
                    child: Column(
                      spacing: 4,
                      children: <Widget>[
                        Icon(AppIcons.grid11),
                        Text("1:1"),
                      ],
                    ),
                  ),
                  FButton(
                    variant: gridAspectRatio == AlbumGridAspectRatio.grid32 ? FButtonVariant.primary : FButtonVariant.outline,
                    selected: gridAspectRatio == AlbumGridAspectRatio.grid32,
                    onPress: (){
                      ref.read(appStateProvider.notifier).setAppStateWith(albumGridAspectRatio: AlbumGridAspectRatio.grid32);
                    },
                    child: Column(
                      spacing: 4,
                      children: <Widget>[
                        Icon(gridOrientation == AlbumGridOrientation.landscape ? AppIcons.grid32 : AppIcons.grid23),
                        Text(gridOrientation == AlbumGridOrientation.landscape ? "3:2" : "2:3"),
                      ],
                    ),
                  ),
                  FButton(
                    variant: gridAspectRatio == AlbumGridAspectRatio.grid43 ? FButtonVariant.primary : FButtonVariant.outline,
                    selected: gridAspectRatio == AlbumGridAspectRatio.grid43,
                    onPress: (){
                      ref.read(appStateProvider.notifier).setAppStateWith(albumGridAspectRatio: AlbumGridAspectRatio.grid43);
                    },
                    child: Column(
                      spacing: 4,
                      children: <Widget>[
                        Icon(gridOrientation == AlbumGridOrientation.landscape ? AppIcons.grid43 : AppIcons.grid34),
                        Text(gridOrientation == AlbumGridOrientation.landscape ? "4:3" : "3:4"),
                      ],
                    ),
                  ),
                  FButton(
                    variant: gridAspectRatio == AlbumGridAspectRatio.grid169 ? FButtonVariant.primary : FButtonVariant.outline,
                    selected: gridAspectRatio == AlbumGridAspectRatio.grid169,
                    onPress: (){
                      ref.read(appStateProvider.notifier).setAppStateWith(albumGridAspectRatio: AlbumGridAspectRatio.grid169);
                    },
                    child: Column(
                      spacing: 4,
                      children: <Widget>[
                        Icon(gridOrientation == AlbumGridOrientation.landscape ? AppIcons.grid169 : AppIcons.grid916),
                        Text(gridOrientation == AlbumGridOrientation.landscape ? "16:9" : "9:16"),
                      ],
                    ),
                  ),
                ],
              ),

            if(sliver == AlbumSliverType.grid)
              FDivider(style: .delta(width: 2), axis: .vertical),

            Text(context.tr(LocaleKeys.album_layout_form_density)),
            Row(
              spacing: 8,
              children: <Widget>[
                FButton(
                  variant: density == AlbumDensity.compact ? FButtonVariant.primary : FButtonVariant.outline,
                  selected: density == AlbumDensity.compact,
                  onPress: (){
                    ref.read(appStateProvider.notifier).setAppStateWith(albumDensity: AlbumDensity.compact);
                  },
                  child: Column(
                    spacing: 4,
                    children: <Widget>[
                      Icon(AppIcons.compact),
                      Text(context.tr(LocaleKeys.album_layout_form_density_compact)),
                    ],
                  ),
                ),
                FButton(
                  variant: density == AlbumDensity.spacious ? FButtonVariant.primary : FButtonVariant.outline,
                  selected: density == AlbumDensity.spacious,
                  onPress: (){
                    ref.read(appStateProvider.notifier).setAppStateWith(albumDensity: AlbumDensity.spacious);
                  },
                  child: Column(
                    spacing: 4,
                    children: <Widget>[
                      Icon(AppIcons.spacious),
                      Text(context.tr(LocaleKeys.album_layout_form_density_spacious)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
