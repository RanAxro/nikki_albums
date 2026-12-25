
import "package:nikki_albums/utils/extension.dart";
import "package:nikki_albums/utils/system/system.dart";
import "package:nikki_albums/gen/app_icons.dart";
import "package:nikki_albums/gen/locale_keys.dart";

import "package:flutter/widgets.dart";
import "dart:io";
import "dart:typed_data";

import "package:easy_localization/easy_localization.dart";
import "package:forui/forui.dart";
import "package:vector_graphics/vector_graphics.dart";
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
        // "资源管理器"
        // NativeFileExplorerLauncher 不可用或者 apps 为空时, 显示"默认应用打开"
        FTileGroupMixin.group(
          children: <FTileMixin>[
            if(Platform.isWindows)
              FTileMixin.tile(
                onPress: (){
                  Explorer.openFile(File(path));
                  controller.hide();
                },
                prefix: VectorGraphic(
                  loader: AssetBytesLoader("assets/icons/windows_explorer.svg"),
                  height: 20,
                ),
                title: Text(context.tr(LocaleKeys.file_open_explorer)),
              ),
            if(Platform.isMacOS)
              FTileMixin.tile(
                onPress: (){
                  Explorer.openFile(File(path));
                  controller.hide();
                },
                prefix: VectorGraphic(
                  loader: AssetBytesLoader("assets/icons/macos_finder.svg"),
                  height: 20,
                ),
                title: Text(context.tr(LocaleKeys.file_open_finder)),
              ),

            if(appsSnapshot.data?.isNotEmpty != true)
              FTileMixin.tile(
                onPress: () async{
                  final OpenResult result = await OpenFile.open(path);
                  controller.hide();

                  if(result.type != ResultType.done && context.mounted){
                    final String title = context.tr(LocaleKeys.file_open_failed_open_file);
                    final String? titleExtra = switch(result.type){
                      ResultType.fileNotFound => context.tr(LocaleKeys.file_open_open_file_error_file_not_found),
                      ResultType.noAppToOpen => context.tr(LocaleKeys.file_open_open_file_error_no_app_to_open),
                      ResultType.permissionDenied => context.tr(LocaleKeys.file_open_open_file_error_permission_denied),
                      _ => null,
                    };

                    showFToast(
                      context: context,
                      title: Text(titleExtra == null ? title : "$title: $titleExtra"),
                      description: Text(result.message),
                    );
                  }
                },
                prefix: SizedBox(
                  width: 24,
                  height: 24,
                  child: Icon(AppIcons.file),
                ),
                title: Text(context.tr(LocaleKeys.file_open_default_app)),
              ),
          ]
        ),

        // 能打开 path 对应的文件的应用列表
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

        // 系统原生"打开方式"弹窗
        if(Platform.isWindows || Platform.isMacOS)
          FTileGroupMixin.group(
            children: <FTileMixin>[
              FTileMixin.tile(
                onPress: () async{
                  try{
                    await Explorer.openWith(File(path));
                  }catch(e){
                    if(context.mounted){
                      showFToast(
                        context: context,
                        title: Text(context.tr(LocaleKeys.file_open_failed_open_file)),
                        description: Text(e.toString()),
                      );
                    }
                  }finally{
                    controller.hide();
                  }
                },
                prefix: SizedBox(
                  width: 24,
                  child: Icon(FLucideIcons.ellipsis),
                ),
                title: Text(context.tr(LocaleKeys.file_open_more_app)),
              ),
            ]
          ),
      ],
      builder: builder,
      child: child,
    );
  }
}
