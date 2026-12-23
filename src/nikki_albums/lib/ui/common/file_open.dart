
import "package:flutter/widgets.dart";
import "dart:io";

import "package:forui/forui.dart";
import "package:forui_hooks/forui_hooks.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:nikki_albums/utils/system/system.dart";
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

    return FPopoverMenu.tiles(
      control: FPopoverControl.managed(
        controller: controller,
      ),
      menu: <FTileGroupMixin>[
        FTileGroupMixin.group(
          children: <FTileMixin>[
            FTileMixin.tile(
              onPress: (){
                Explorer.openFile(File(path));
                controller.hide();
              },
              prefix: Icon(FLucideIcons.folder),
              title: Text("文件资源管理器"),
            ),
            FTileMixin.tile(
              onPress: (){
                OpenFile.open(path);
                controller.hide();
              },
              prefix: Icon(FLucideIcons.file),
              title: Text("系统应用"),
            ),
          ]
        ),
      ],
      builder: builder,
      child: child,
    );
  }
}
