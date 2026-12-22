
export "js_runner.dart";

import "js_runner.dart";
import "../reader/reader.dart";
import "../runtime/js_runtime.dart";
import "../../model/event_handler.dart";
import "../../model/exception.dart";
import "package:nikki_albums/modules/n_general_file_system/domain/n_general_file_system.dart";
import "package:nikki_albums/modules/config_helper/model/image_rule.dart";
import "package:nikki_albums/gen/rust/config/plugin.dart";
import "package:nikki_albums/gen/rust/config/game.dart";
import "package:nikki_albums/gen/rust/config/rules/text_rule.dart";
import "package:nikki_albums/gen/rust/config/rules/icon_rule.dart";

import "package:quickjs_engine/js_eval_result.dart";
import "package:path/path.dart" as p;


abstract class PluginRunner{
  static Future<PluginRunner> init({
    required PluginReader reader,
    required Set<Object> permission,
    required PluginEventHandler eventHandler,
  }) async{
    final PluginInfo info = await reader.readInfo();

    switch(info.scriptInfo){
      case ScriptInfo_NES():
      // TODO: Handle this case.
        throw UnimplementedError();
      case ScriptInfo_JS(field0: final scriptInfo):
        final Map<String, String> modules = {};
        for(final MapEntry<String, String> entry in scriptInfo.modules.entries){
          final String scriptPath = p.join(p.dirname(scriptInfo.entrance), entry.value);
          modules[entry.key] = await reader.readFileAsString(scriptPath);
        }
        final PluginJSRuntime runtime = await PluginJSRuntime.init(
          permission: permission,
          eventHandler: eventHandler,
          moduleHandler: (String moduleName){
            return modules[moduleName] ?? "";
          },
        );
        final String entrance = await reader.readFileAsString(scriptInfo.entrance);
        final JsEvalResult result = await runtime.evaluate(entrance);
        if(result.isError){
          await runtime.dispose();
          throw PluginScriptMalfunctionedException(scriptType: "JS", script: entrance, error: result.stringResult);
        }
        return PluginJSRunner(reader: reader, runtime: runtime);
      case ScriptInfo_Wasm():
      // TODO: Handle this case.
        throw UnimplementedError();
    }
  }


  final PluginReader reader;

  const PluginRunner({required this.reader});

  Future<List<ObtainedDeviceGame>> searchDeviceGame(String uniqueId, NGeneralFileSystem fsHandler);

  Future<PickedDeviceGameResult> notifyPickDeviceGame(String uniqueId, NGeneralFileSystem fsHandler, String name);

  TextRule getDeviceGameName(DeviceGame deviceGame);

  IconRule? getDeviceGameIcon(DeviceGame deviceGame);

  Future<List<String>> searchAccount(NGeneralFileSystem fsHandler, DeviceGame deviceGame);

  Future<TextRule?> getAccountName(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String account);

  Future<ImageRule?> getAccountAvatar(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String account);

  Future<AddedCustomAccountResult> notifyAddCustomAccount(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String account);

  Future<List<String>> searchAlbum(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account);

  Future<String> getDefaultAlbum(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account);

  String getAlbumCategory(DeviceGame deviceGame, String? account, String albumType);

  TextRule getAlbumCategoryName(DeviceGame deviceGame, String? account, String category);

  TextRule getAlbumName(DeviceGame deviceGame, String? account, String albumType);

  TextRule? getAlbumDescription(DeviceGame deviceGame, String? account, String albumType);

  IconRule? getAlbumIcon(DeviceGame deviceGame, String? account, String albumType);

  Future<String> getAlbumPath(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType);

  Future<String?> getAlbumMediaIfFile(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType, String filePath);

  Future<String?> getAlbumMediaIfDir(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType, String dirPath);

  Future<String?> getAlbumMediaCoverIfFile(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType, String filePath);

  Future<String?> getAlbumMediaCoverIfDir(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType, String dirPath);

  Future<String?> getAlbumMediaThumbnailIfFile(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType, String filePath);

  Future<String?> getAlbumMediaThumbnailIfDir(NGeneralFileSystem fsHandler, DeviceGame deviceGame, String? account, String albumType, String dirPath);

  void dispose();
}