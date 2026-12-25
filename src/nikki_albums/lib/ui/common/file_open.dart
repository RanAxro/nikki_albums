
import "package:easy_localization/easy_localization.dart";
import "package:nikki_albums/gen/locale_keys.dart";
import "package:nikki_albums/utils/extension.dart";
import "package:nikki_albums/utils/system/system.dart";

import "package:flutter/widgets.dart";
import "dart:io";
import "dart:typed_data";

import "package:forui/forui.dart";
import "package:forui_hooks/forui_hooks.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:native_file_explorer_launcher/native_file_explorer_launcher.dart";
import "package:open_file/open_file.dart";


class FileOpenPopoverMenu extends HookWidget{
  final String path;
  final Widget Function(BuildContext, FPopoverController, Widget?) builder;
  final Widget? child;

  const FileOpenPopoverMenu({
    super.key,
    required this.path,
    this.builder = FPopover.defaultBuilder,
    this.child,
  });

  @override
  Widget build(BuildContext context){
    final FPopoverController controller = useFPopoverController();
    final Future<List<AppHandler>> appsFuture = useMemoized((){
      if(!NativeFileExplorerLauncher.isSupported){
        return Future<List<AppHandler>>.value(const <AppHandler>[]);
      }
      return NativeFileExplorerLauncher.getApplications(path);
    }, <Object?>[path]);
    final AsyncSnapshot<List<AppHandler>> appsSnapshot = useFuture(appsFuture);

    return FPopoverMenu.tiles(
      control: FPopoverControl.managed(controller: controller),
      menu: <FTileGroupMixin>[
        FTileGroupMixin.group(
          children: <FTileMixin>[
            if(Platform.isWindows)
              FTileMixin.tile(
                onPress: (){
                  Explorer.openFile(File(path));
                  controller.hide();
                },
                prefix: Icon(FLucideIcons.folder),
                title: Text(context.tr(LocaleKeys.file_open_explorer)),
              ),
            if(Platform.isMacOS)
              FTileMixin.tile(
                onPress: (){
                  Explorer.openFile(File(path));
                  controller.hide();
                },
                prefix: Icon(FLucideIcons.folder),
                title: Text(context.tr(LocaleKeys.file_open_finder)),
              ),

            if(appsSnapshot.data?.isNotEmpty != true)
              FTileMixin.tile(
                onPress: () async{
                  final OpenResult result = await OpenFile.open(path);
                  controller.hide();
                },
                prefix: Icon(FLucideIcons.file),
                title: Text(context.tr(LocaleKeys.file_open_default_app)),
              ),
          ]
        ),

        if(appsSnapshot.data?.isNotEmpty == true)
          FTileGroupMixin.group(
            children: <FTileMixin>[
              for(final AppHandler app in appsSnapshot.data!)
                FTileMixin.tile(
                  onPress: () async{
                    try{
                      await NativeFileExplorerLauncher.openFile(path, application: app);
                    }catch(e){
                      if(context.mounted){
                        showFToast(
                          context: context,
                          icon: app.icon.let((Uint8List bytes) => Image.memory(bytes, height: 24)),
                          title: Text(context.tr(LocaleKeys.file_open_failed_open_file)),
                          description: Text(e.toString()),
                        );
                      }
                    }finally{
                      controller.hide();
                    }
                  },
                  prefix: app.icon.let((Uint8List bytes) => Image.memory(bytes, height: 24)),
                  title: Text(app.name),
                ),
            ]
          ),
      ],
      builder: builder,
      child: child,
    );
  }
}
