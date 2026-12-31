
import "reader.dart";
import "../../model/exception.dart";
import "package:nikki_albums/gen/rust/config/plugin.dart";
import "package:nikki_albums/gen/rust/archive/zip/memory_zip_archive.dart";

import "package:flutter/services.dart";

import "package:path/path.dart" as p;


Future<PluginReader> getBundlePluginReaderByKey(String key) async{
  final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final Set<String> list = manifest.listAssets().toSet();

  if(list.contains(key)){
    return BundleArchivePluginReader(key);
  }

  for(final String cur in list){
    if(p.posix.equals(cur, key)){
      return BundleArchivePluginReader(key);
    }
  }
  return BundlePluginReader._(key, Future<Set<String>>.value(list.toSet()));
}

class BundlePluginReader extends PluginReader{
  final String key;
  final Future<Set<String>> _list;

  const BundlePluginReader._(this.key, this._list);

  factory BundlePluginReader(String key){
    return BundlePluginReader._(key, _load(key));
  }

  static Future<Set<String>> _load(String key) async{
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest.listAssets().toSet();
  }

  @override
  Future<PluginInfo> readInfo() async{
    final Uint8List bytes = await readFile(infoFileName);
    return PluginInfo.fromJsonBytes(json: bytes);
  }

  @override
  Future<bool> existFile(String filename) async{
    final String target = p.posix.normalize(p.posix.join(key, filename));
    if(!p.posix.isWithin(key, target)){
      return false;
    }

    final Set<String> list = await _list;
    if(list.contains(target)){
      return true;
    }

    for(final String cur in list){
      if(p.posix.equals(cur, target)){
        return true;
      }
    }
    return false;
  }

  @override
  Future<Uint8List> readFile(String filename) async{
    final String target = p.posix.normalize(p.posix.join(key, filename));
    if(!p.posix.isWithin(key, target)){
      throw FailedReadFileException(key, filename);
    }

    final ByteData data = await rootBundle.load(target);
    return data.buffer.asUint8List();
  }
}

class BundleArchivePluginReader extends PluginReader{
  final String key;
  final Future<MemoryZipArchive> _archive;

  const BundleArchivePluginReader._(this.key, this._archive);

  factory BundleArchivePluginReader(String key){
    return BundleArchivePluginReader._(key, _load(key));
  }

  static Future<MemoryZipArchive> _load(String key) async{
    final ByteData bundle = await rootBundle.load(key);
    return MemoryZipArchive.fromBytes(bytes: bundle.buffer.asUint8List());
  }

  @override
  Future<PluginInfo> readInfo() async{
    final MemoryZipArchive archive = await _archive;
    final Uint8List bytes = await archive.readByName(name: infoFileName);
    return PluginInfo.fromJsonBytes(json: bytes);
  }

  @override
  Future<bool> existFile(String filename) async{
    final MemoryZipArchive archive = await _archive;
    return archive.contains(name: filename);
  }

  @override
  Future<Uint8List> readFile(String filename) async{
    final MemoryZipArchive archive = await _archive;
    return archive.readByName(name: filename);
  }
}
