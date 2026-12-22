async function importDependentModules(){
  return {
    game: await import("game"),
  };
}

importDependentModules().then(modules => {
  api.registerLoc({
    "zh-CN": "locs/zh-CN.json",
    "en-US": "locs/en-US.json",
  });

  api.registerGame({
    "uuid": "70dd0fc4-e405-4b1a-b6da-e5ce4a2a4b01",
    "name": Text.tr("infinityNikki"),
    "icon": Icon.image("icons/infinity_nikki.png"),
    "connect_method": "Native",
    "search_device_game": modules.game.searchDeviceGameInWindows,
    "get_device_game_name": modules.game.getDeviceGameName,
    "get_device_game_icon": modules.game.getDeviceGameIcon,
    "search_account": modules.game.searchAccount,
    "get_account_name": modules.game.getAccountName,
    "get_account_avatar": modules.game.getAccountAvatar,
    "device_game_picker": {
      "tip": {
        "text": "请定位到 X6Game 文件夹。您可以在无限暖暖启动器右下角“打开安装位置”找到 X6Game 的位置",
      },
      "path_text_field_label": {
        "text": "游戏路径",
      },
      "path_text_field_hint": {
        "text": "X6Game文件夹路径",
      },
      "picker_title": {
        "text": "请选择X6Game文件夹",
      },
      "on_pick_device_game": modules.game.onPickDeviceGameInWindows,
    },
    "custom_account_adder": {
      "tip": {
        "text": "",
      },
      "account_text_field_label": {
        "text": "uid",
      },
      "account_text_field_hint": {
        "text": "请输入uid",
      },
      "on_add_custom_account": modules.game.onAddCustomAccount,
    },
    "search_album": modules.game.searchAlbum,
    "getDefaultAlbum": modules.game.getDefaultAlbum,
    "get_album_category": modules.game.getAlbumCategory,
    "get_album_category_name": modules.game.getAlbumCategoryName,
    "get_album_name": modules.game.getAlbumName,
    "get_album_description": modules.game.getAlbumDescription,
    "get_album_icon": modules.game.getAlbumIcon,
    "get_album_path": modules.game.getAlbumPath,
    "get_album_media_if_file": modules.game.getAlbumMediaIfFile,
    "get_album_media_if_dir": modules.game.getAlbumMediaIfDir,
    "get_album_media_cover_if_file": modules.game.getAlbumMediaCoverIfFile,
    "get_album_media_cover_if_dir": modules.game.getAlbumMediaCoverIfDir,
    "get_album_media_thumbnail_if_file": modules.game.getAlbumMediaThumbnailIfFile,
    "get_album_media_thumbnail_if_dir": modules.game.getAlbumMediaThumbnailIfDir,
  });
});



