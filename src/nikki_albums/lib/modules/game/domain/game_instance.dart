
import "package:nikki_albums/gen/rust/config/game.dart";
import "package:nikki_albums/modules/plugin/plugin.dart";
import "package:nikki_albums/modules/n_general_file_system/domain/n_general_file_system.dart";
import "package:nikki_albums/gen/rust/config/rules/text_rule.dart";
import "package:nikki_albums/gen/rust/config/rules/icon_rule.dart";
import "package:nikki_albums/modules/config_helper/model/image_rule.dart";

import "package:nikki_albums/modules/plugin/model/game_helper.dart";


GameInstance? tryGenerateGameInstance(DeviceGame deviceGame, PluginManager manager){
  if(deviceGame.connectMethod == GameConnectionMethod.native){
    final NNativeFileSystem fsHandler = NNativeFileSystem.connect(deviceGame.installPath);
    final PluginRunner? runner = manager.getInstanceRunnerByUuid(GameHelper.getOwnershipByUniqueId(deviceGame.uniqueId));
    if(runner == null){
      return null;
    }
    return GameInstance(deviceGame: deviceGame, fsHandler: fsHandler, runner: runner);
  }
  return null;
}


class GameInstance{
  final DeviceGame deviceGame;
  final NGeneralFileSystem fsHandler;
  final PluginRunner runner;

  GameInstance({
    required this.deviceGame,
    required this.fsHandler,
    required this.runner,
  });

  String get pluginUuid => GameHelper.getOwnershipByUniqueId(deviceGame.uniqueId);
  String get gameUuid => GameHelper.getUuidByUniqueId(deviceGame.uniqueId);

  TextRule getName(){
    return runner.getDeviceGameName(deviceGame);
  }
  IconRule? getIcon(){
    return runner.getDeviceGameIcon(deviceGame);
  }
  Future<List<String>> searchAccount(){
    return runner.searchAccount(fsHandler, deviceGame);
  }
  Future<TextRule?> getAccountName(String account){
    return runner.getAccountName(fsHandler, deviceGame, account);
  }
  Future<ImageRule?> getAccountAvatar(String account){
    return runner.getAccountAvatar(fsHandler, deviceGame, account);
  }
  Future<List<String>> searchAlbum(String? account){
    return runner.searchAlbum(fsHandler, deviceGame, account);
  }
  Future<String> getDefaultAlbum(String? account){
    return runner.getDefaultAlbum(fsHandler, deviceGame, account);
  }
  String getAlbumCategory(String? account, String albumType){
    return runner.getAlbumCategory(deviceGame, account, albumType);
  }
  TextRule getAlbumCategoryName(String? account, String category){
    return runner.getAlbumCategoryName(deviceGame, account, category);
  }
  TextRule getAlbumName(String? account, String albumType){
    return runner.getAlbumName(deviceGame, account, albumType);
  }
  TextRule? getAlbumDescription(String? account, String albumType){
    return runner.getAlbumDescription(deviceGame, account, albumType);
  }
  IconRule? getAlbumIcon(String? account, String albumType){
    return runner.getAlbumIcon(deviceGame, account, albumType);
  }
}
