const env = api.environment;
const p = api.path;
const fs = api.fileSystem;
const wr = api.windowsRegistry;

const windowsGameSearcherPaperConfig = {
  paper: "C:\\Users\\{username}\\AppData\\Local\\InfinityNikki Launcher\\config.ini",
  paperGlobal: "C:\\Users\\{username}\\AppData\\Local\\InfinityNikkiGlobal Launcher\\config.ini",
};

const windowsGameSearcherRegistryConfig = {
  paper: [
    {
      hive: wr.HKEY_CURRENT_USER,
      path: "Software\\InfinityNikki Launcher",
      key: "",
      locateToInstall: "InfinityNikki",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths\\InfinityNikki Launcher.exe",
      key: "",
      locateToInstall: "..\\InfinityNikki",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\InfinityNikki Launcher",
      key: "DisplayIcon",
      locateToInstall: "..\\InfinityNikki",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\InfinityNikki Launcher",
      key: "UninstallString",
      locateToInstall: "..\\InfinityNikki",
    },
  ],
  paperGlobal: [
    {
      hive: wr.HKEY_CURRENT_USER,
      path: "Software\\InfinityNikkiGlobal Launcher",
      key: "",
      locateToInstall: "InfinityNikkiGlobal",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths\\InfinityNikkiGlobal Launcher.exe",
      key: "",
      locateToInstall: "..\\InfinityNikkiGlobal",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\InfinityNikkiGlobal Launcher",
      key: "DisplayIcon",
      locateToInstall: "..\\InfinityNikkiGlobal",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\InfinityNikkiGlobal Launcher",
      key: "InstallPath",
      locateToInstall: "InfinityNikkiGlobal",
    },
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\InfinityNikkiGlobal Launcher",
      key: "UninstallString",
      locateToInstall: "..\\InfinityNikkiGlobal",
    },
  ],
  taptap: [
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\TapTap\\Games\\247283",
      key: "InstallPath",
      locateToInstall: "InfinityNikki Launcher\\InfinityNikki",
    },
  ],
  bilibili: [
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\InfinityNikkiBili Launcher",
      key: "InstallPath",
      locateToInstall: "InfinityNikki",
    },
  ],
  steam: [
    {
      hive: wr.HKEY_LOCAL_MACHINE,
      path: "SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\Steam App 3164330",
      key: "InstallLocation",
      locateToInstall: "InfinityNikki",
    },
  ],
};

const gameChannelIconPath = {
  paper: "icons/paper.png",
  paperGlobal: "icons/paper.png",
  taptap: "icons/taptap.png",
  bilibili: "icons/bilibili.png",
  steam: "icons/steam.png",
};

const gameAlbumConfig = {
  nikkiPhoto: {
    path: "Saved/GamePlayPhotos/{uid}/NikkiPhotos_HighQuality/",
    needUid: true,
  },
  nikkiPhotoThumbnail: {
    path: "Saved/GamePlayPhotos/{uid}/NikkiPhotos_LowQuality/",
    needUid: true,
  },
  magazinePhoto: {
    path: "Saved/GamePlayPhotos/{uid}/MagazinePhotos/",
    needUid: true,
  },
  clockInPhoto: {
    path: "Saved/GamePlayPhotos/{uid}/ClockInPhoto/",
    needUid: true,
  },
  localPhoto: {
    path: "Saved/GamePlayPhotos/{uid}/LocalPhotos/",
    needUid: true,
  },
  diyBadge: {
    path: "Saved/GamePlayPhotos/{uid}/DIYBadge/",
    needUid: true,
  },
  collage: {
    path: "Saved/GamePlayPhotos/{uid}/Collage/HighQuality/",
    needUid: true,
  },
  collageThumbnail: {
    path: "Saved/GamePlayPhotos/{uid}/Collage/LowQuality/",
    needUid: true,
  },
  collageRef: {
    path: "Saved/GamePlayPhotos/{uid}/Collage/CollagePhoto/",
    needUid: true,
  },
  eventPhoto: {
    path: "Saved/GamePlayPhotos/{uid}/EventPhotos/",
    needUid: true,
  },
  biologicalinvestigation: {
    path: "Saved/GamePlayPhotos/{uid}/Biologicalinvestigation/",
    needUid: true,
  },
  cloudPhoto1: {
    path: "Saved/GamePlayPhotos/{uid}/CloudPhotos/",
    needUid: true,
  },
  cloudPhoto2: {
    path: "Saved/GamePlayPhotos/{uid}/CloudPhotos_LowQuality/",
    needUid: true,
  },
  screenShot: {
    path: "Saved/ScreenShot/",
    needUid: false,
  },
  share: {
    path: "Saved/Share/",
    needUid: false,
  },
  card: {
    path: "Saved/Card/",
    needUid: false,
  },
  customAvatar: {
    path: "Saved/CustomAvatar/{uid}/",
    needUid: true,
  },
  customCard: {
    path: "Saved/CustomCard/{uid}/",
    needUid: true,
  },
  customFurniturePhoto: {
    path: "Saved/CustomFurniturePhoto/{uid}/",
    needUid: true,
  },
  customHomeBoardPhoto: {
    path: "Saved/CustomHomeBoardPhoto/{uid}/",
    needUid: true,
  },
  homeTemplate: {
    path: "Saved/HomeTemplate/{uid}/",
    needUid: true,
  },
  plantDyeing: {
    path: "Saved/PlantDyeing/",
    needUid: false,
  },
  photoGraph: {
    path: "Saved/PhotoGraph/",
    needUid: false,
  },
  editorPhoto: {
    path: "Saved/EditorPhoto/Nikki/",
    needUid: false,
  },
  editorPhotoTemplate: {
    path: "Saved/EditorPhoto/Nikki/Template/",
    needUid: false,
  },
  homeAuditFile: {
    path: "Saved/GamePlayPhotos/HomeAudit/AuditFile/",
    needUid: false,
  },
  homeAuditTimeShot: {
    path: "Saved/GamePlayPhotos/HomeAudit/TimeShot/",
    needUid: false,
  },
  homeAuditBadgeWall: {
    path: "Saved/GamePlayPhotos/HomeAudit/BadgeWall/",
    needUid: false,
  },
  homeAuditBadgeWallReport: {
    path: "Saved/GamePlayPhotos/HomeAudit/BadgeWallReport/",
    needUid: false,
  },
  videos: {
    path: "Saved/GamePlayPhotos/{uid}/Videos",
    needUid: true,
  },
  externalVideos: {
    path: "Video",
    needUid: false,
  },
  tempImgSequence: {
    path: "Saved/TempImgSequence/",
    needUid: false,
  },
  customWigetRT: {
    path: "Saved/CustomWigetRT/",
    needUid: false,
  },
  obsolete: {
    path: "Saved/Obsolete/",
    needUid: false,
  },
  photo: {
    path: "Saved/Photo/",
    needUid: false,
  },
  homeFurnitureThreeView: {
    path: "Saved/HomeFurnitureThreeView/",
    needUid: false,
  },
}


export async function searchDeviceGameInWindows(fsHandler){
  let res = {};

  let username = env.getLocalHostname();
  for(const [channel, configPath] of Object.entries(windowsGameSearcherPaperConfig)){
    try{
      let cfgPath = configPath.replace("{username}", username);
      let cfgString = await fsHandler.readString(cfgPath);
      let cfg = api.iniDecode(cfgString);
      let installPath = cfg.Download.gameDir;
      installPath = p.join(installPath, "X6Game");
      installPath = p.canonicalize(installPath);
      res[installPath] = new ObtainedDeviceGame(installPath, {
        "channel": channel,
      });
    }catch(_){
      continue;
    }
  }

  for(const [channel, registryConfigList] of Object.entries(windowsGameSearcherRegistryConfig)){
    for(const registryConfig of registryConfigList){
      try{
        let obtainedPath = wr.readString(
          registryConfig.hive,
          registryConfig.path,
          registryConfig.key,
        );
        let installPath = p.join(obtainedPath, registryConfig.locateToInstall);
        installPath = p.join(installPath, "X6Game");
        installPath = p.canonicalize(installPath);
        res[installPath] = new ObtainedDeviceGame(installPath, {
          "channel": channel,
        });
      }catch(_){
        continue;;
      }
    }
  }

  return Object.values(res);
}

export async function onPickDeviceGameInWindows(fsHandler, name){
  const target = "x6game";

  if(fsHandler.path){
    const idx = fsHandler.path.toLowerCase().indexOf(target);
    if(idx !== -1){
      const x6gamePath = p.relative(fsHandler.path.slice(0, idx + target.length), fsHandler.path);
      return buildCustomDeviceGame(x6gamePath, name);
    }
  }

  if(fsHandler.name.toLowerCase() === target){
    return buildCustomDeviceGame("", name);
  }

  const next = (await fsHandler.list("")).dirs;
  for(const dirPath of next){
    const dirName = p.basename(dirPath);
    if(dirName.toLowerCase() === target){
      return buildCustomDeviceGame(dirName, name);
    }
  }
  
  return PickedDeviceGameResult.err();
}

function buildCustomDeviceGame(installPath, name){
  return PickedDeviceGameResult.ok(new ObtainedDeviceGame(installPath, {
    "channel": "custom",
    "custom_name": name,
  }));
}

export function getDeviceGameName(deviceGame){
  if(deviceGame.info.channel == "custom"){
    return Text.l(deviceGame.info.custom_name);
  }
  return Text.tr(`channel.${deviceGame.info.channel}`);
}

export function getDeviceGameIcon(deviceGame){
  if(deviceGame.info.channel == "custom"){
    return null;
  }
  return Icon.image(gameChannelIconPath[deviceGame.info.channel]);
}

export async function searchAccount(fsHandler, deviceGame){
  let uidDirParentPaths = new Set();
  let res = new Set();

  for(const [album, config] of Object.entries(gameAlbumConfig)){
    if(!config.needUid){
      continue;
    }
    const idx = config.path.indexOf("{uid}");
    if(idx === -1){
      continue;
    }
    let uidDirParentPath = config.path.slice(0, idx);
    uidDirParentPaths.add(uidDirParentPath);
  }

  for(const uidDirParentPath of uidDirParentPaths){
    if(!(await fsHandler.isDir(uidDirParentPath))){
      continue;
    }
    const uidDirs = (await fsHandler.list(uidDirParentPath)).dirs;
    for(const uidDir of uidDirs){
      const uid = p.basename(uidDir);
      if(isValidUidFormat(uid)){
        res.add(uid);
      }
    }
  }
  return Array.from(res);
}

export async function getAccountName(fsHandler, deviceGame, account){
  return Text.l(account);
}

export async function getAccountAvatar(fsHandler, deviceGame, account){
  const avatarDirPath = gameAlbumConfig.customAvatar.path.replaceAll("{uid}", account);
  const avatarFilePaths = (await fsHandler.list(avatarDirPath)).files;
  let avatars = [];
  for(const avatarFilePath of avatarFilePaths){
    const modified = (await fsHandler.stat(avatarFilePath)).modified;
    avatars.push({
      path: avatarFilePath,
      modified: modified,
    });
  }
  avatars.sort((a, b) => b.modified - a.modified);
  return Image.fs(fsHandler, avatars[0].path);
}

export async function onAddCustomAccount(fsHandler, deviceGame, account){
  if(isValidUidFormat(account)){
    return AddedCustomAccountResult.ok(account);
  }
  return AddedCustomAccountResult.err(Text.tr("addedCustomAccountFormatError"));
}

export async function searchAlbum(fsHandler, deviceGame, account){
  return [
    "nikkiPhoto",
    "magazinePhoto",
    "collage",
    "plantDyeing",
    "externalVideos",
  ];
}

export function getAlbumCategory(deviceGame, account, albumType){
  if(albumType == "nikkiPhoto" || albumType == "magazinePhoto"){
    return "momoAlbum";
  }
  return "defaultCategory";
}

export function getDefaultAlbum(deviceGame, account){
  return {
    "category": "momoAlbum",
    "album_type": "nikkiPhoto",
  };
}

export function getAlbumCategoryName(deviceGame, account, category){
  if(category === "momoAlbum"){
    return {
      "text": "大喵相册",
    };
  }
  return {
    "text": "",
  };
}

export function getAlbumName(deviceGame, account, albumType){
  if(albumType === "nikkiPhoto"){
    return {
      "text": "暖暖相册",
    };
  }
  if(albumType === "collage"){
    return {
      "text": "趣味拼图",
    };
  }
  return {
    "text": "其他相册",
  };
}

export function getAlbumDescription(deviceGame, account, albumType){
  if(albumType === "nikkiPhoto"){
    return {
      "text": "这是暖暖相册",
    };
  }
  if(albumType === "collage"){
    return {
      "text": "这是趣味拼图",
    };
  }
  return null;
}

export function getAlbumIcon(deviceGame, account, albumType){
  if(albumType === "nikkiPhoto"){
    return {
      "path": "icons/paper.png",
    };
  }
  return null;
}

export async function getAlbumPath(fsHandler, deviceGame, account, albumType){
  const config = gameAlbumConfig[albumType];
  let path = config.path;
  if(config.needUid){
    path = path.replaceAll("{uid}", account);
  }
  return path;
}

export async function getAlbumMediaIfFile(fsHandler, deviceGame, account, albumType, filePath){
  return filePath;
}

export async function getAlbumMediaIfDir(fsHandler, deviceGame, account, albumType, dirPath){
  return dirPath;
}

export async function getAlbumMediaCoverIfFile(fsHandler, deviceGame, account, albumType, filePath){
  return filePath;
}

export async function getAlbumMediaCoverIfDir(fsHandler, deviceGame, account, albumType, dirPath){
  return dirPath;
}

export async function getAlbumMediaThumbnailIfFile(fsHandler, deviceGame, account, albumType, filePath){
  return filePath;
}

export async function getAlbumMediaThumbnailIfDir(fsHandler, deviceGame, account, albumType, dirPath){
  return dirPath;
}

function isValidUidFormat(str){
  return typeof str === "string" && /^[0-9]{9}$/.test(str);
}