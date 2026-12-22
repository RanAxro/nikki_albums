
import "layout_form.dart";
import "../domain/album_controller.dart";
import "package:nikki_albums/modules/config_helper/domain/config_helper.dart";
import "package:nikki_albums/modules/game/domain/game_instance.dart";
import "package:nikki_albums/modules/media_library/media_library.dart";
import "package:nikki_albums/modules/plugin/model/game_helper.dart";
import "package:nikki_albums/ui/common/common.dart";
import "package:nikki_albums/gen/app_icons.dart";
import "package:nikki_albums/gen/rust/config/game.dart";
import "package:nikki_albums/gen/rust/config/rules/icon_rule.dart";
import "package:nikki_albums/gen/rust/config/rules/text_rule.dart";
import "package:nikki_albums/gen/locale_keys.dart";
import "package:nikki_albums/utils/extension.dart";

import "package:flutter/widgets.dart";

import "package:easy_localization/easy_localization.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:forui/forui.dart";



const String _sortingAndClassificationGroupId = "SortingAndClassificationForm";

class AlbumToolbar<T extends MediaItem> extends ConsumerWidget{
  final AlbumController<T> controller;

  const AlbumToolbar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return Row(
      children: <Widget>[
        ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? child){
            return FButton(
              variant: FButtonVariant.ghost,
              selected: controller.reverse,
              onPress: (){
                controller.toggleReverse();
              },
              child: Icon(FLucideIcons.sortAsc),
            );
          },
        ),


      ],
    );
  }
}

class GameAlbumToolBar<T extends MediaItem> extends ConsumerWidget{
  final AlbumController<T> controller;
  final GameInstance gameInstance;
  final DeviceGameSession session;
  final void Function(String? albumType) onAlbumChange;

  const GameAlbumToolBar({
    super.key,
    required this.controller,
    required this.gameInstance,
    required this.session,
    required this.onAlbumChange,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref){
    return Row(
      children: <Widget>[
        SizedBox(
          width: 150,
          child: GameAlbumSelect(
            gameInstance: gameInstance,
            session: session,
            onChange: onAlbumChange,
          ),
        ),

        Expanded(child: const SizedBox()),

        FTooltip(
          tipAnchor: .topCenter,
          childAnchor: .bottomCenter,
          tipBuilder: (_, _) => Text(context.tr(LocaleKeys.album_toolbar_select_all)),
          child: FButton.icon(
            variant: .ghost,
            onPress: controller.selectAll,
            child: Icon(AppIcons.selectAll),
          ),
        ),
        FTooltip(
          tipAnchor: .topCenter,
          childAnchor: .bottomCenter,
          tipBuilder: (_, _) => Text(context.tr(LocaleKeys.album_toolbar_invert_all)),
          child: FButton.icon(
            variant: .ghost,
            onPress: controller.invertAll,
            child: Icon(AppIcons.invertAll),
          ),
        ),
        FTooltip(
          tipAnchor: .topCenter,
          childAnchor: .bottomCenter,
          tipBuilder: (_, _) => Text(context.tr(LocaleKeys.album_toolbar_deselect_all)),
          child: FButton.icon(
            variant: .ghost,
            onPress: controller.unselectAll,
            child: Icon(AppIcons.deselectAll),
          ),
        ),

        FPopover(
          groupId: _sortingAndClassificationGroupId,
          popoverAnchor: .topCenter,
          childAnchor: .bottomCenter,
          popoverBuilder: (_, _){
            return SortingAndClassificationForm<T, AlbumController<T>>(
              selectGroupId: _sortingAndClassificationGroupId,
              controller: controller,
            );
          },
          builder: (_, FPopoverController controller, _){
            return FTooltip(
              tipAnchor: .topCenter,
              childAnchor: .bottomCenter,
              tipBuilder: (_, _) => Text(context.tr(LocaleKeys.album_toolbar_sorting_and_classification)),
              child: FButton.icon(
                variant: .ghost,
                size: .sm,
                onPress: controller.toggle,
                child: const Icon(AppIcons.sort),
              ),
            );
          },
        ),

        FPopover(
          popoverAnchor: .topCenter,
          childAnchor: .bottomCenter,
          popoverBuilder: (_, _) => AlbumLayoutForm(),
          builder: (_, FPopoverController controller, _){
            return FTooltip(
              tipAnchor: .topCenter,
              childAnchor: .bottomCenter,
              tipBuilder: (_, _) => Text(context.tr(LocaleKeys.album_toolbar_layout)),
              child: FButton.icon(
                variant: .ghost,
                size: .sm,
                onPress: controller.toggle,
                child: const Icon(AppIcons.layout),
              ),
            );
          },
        ),

      ],
    );
  }
}

class GameAlbumSelect extends StatelessWidget{
  final GameInstance gameInstance;
  final DeviceGameSession session;
  final void Function(String? albumType) onChange;

  const GameAlbumSelect({
    super.key,
    required this.gameInstance,
    required this.session,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context){
    final String pluginUuid = GameHelper.getOwnershipByUniqueId(session.deviceGame.uniqueId);
    final String? account = session.account;

    return FutureBuilder<List<String>>(
      future: gameInstance.searchAlbum(account),
      builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot){
        if(snapshot.connectionState == ConnectionState.none || snapshot.connectionState == ConnectionState.waiting){
          return nil;
        }
        if(snapshot.hasError || snapshot.data == null){
          return nil;
        }

        final List<String> albums = snapshot.data!;
        final Map<String, List<String>> albumsWithCategory = <String, List<String>>{};
        for(final String albumType in albums){
          final String category = gameInstance.getAlbumCategory(account, albumType);
          (albumsWithCategory[category] ??= <String>[]).add(albumType);
        }
        return FSelect<String>.rich(
          control: FSelectControl<String>.lifted(
            value: session.album,
            onChange: onChange,
          ),
          hint: context.tr(LocaleKeys.album_toolbar_type),
          contentDivider: FItemDivider.full,
          format: (String albumType) => TextRuleHelper.resolve(gameInstance.getAlbumName(account, albumType), context: context, pluginUuid: pluginUuid),
          contentConstraints: const FPortalConstraints(
            minWidth: 200,
            maxWidth: 300,
          ),
          contentScrollHandles: true,
          builder: (BuildContext context, FSelectStyle style, Set<FTextFieldVariant> states, Widget child){
            return child;
          },
          children: <FSelectItemMixin>[
            for(final MapEntry<String, List<String>> entry in albumsWithCategory.entries)
              FSelectItemMixin.richSection(
                label: Text(TextRuleHelper.resolve(gameInstance.getAlbumCategoryName(account, entry.key), context: context, pluginUuid: pluginUuid)),
                children: <FSelectItem<String>>[
                  for(final String albumType in entry.value)
                    FSelectItem<String>.item(
                      prefix: gameInstance.getAlbumIcon(account, albumType).let((IconRule r){
                        return SizedBox(
                          height: 20,
                          child: IconRuleHelper.resolve(r, reader: gameInstance.runner.reader),
                        );
                      }),
                      title: Text(TextRuleHelper.resolve(gameInstance.getAlbumName(account, albumType), context: context, pluginUuid: pluginUuid)),
                      subtitle: gameInstance.getAlbumDescription(account, albumType).let((TextRule r){
                        return Text(TextRuleHelper.resolve(r, context: context, pluginUuid: pluginUuid));
                      }),
                      value: albumType,
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
