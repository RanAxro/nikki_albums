
import "runner/runner.dart";
import "reader/reader.dart";
import "../model/plugin_source.dart";
import "../model/event_handler.dart";
import "../model/exception.dart";
import "package:nikki_albums/gen/rust/archive/zip/zip_archive.dart";
import "package:nikki_albums/gen/rust/archive/zip/memory_zip_archive.dart";

import "package:flutter/services.dart";
import "dart:io";

import "package:path/path.dart" as p;


class Plugin{
  final PluginSource source;

  Plugin(this.source);

  Future<PluginReader> getReader() async{
    switch(source){
      case PluginSource_FS(:final FileSystemEntity position):
        return _getFSReader(position);
      case PluginSource_Bundle(:final String key):
        return _getBundleReader(key);
    }
  }

  Future<PluginReader> _getFSReader(FileSystemEntity position) async{
    if(position is File){
      try{
        final ZipArchive zipArchive = await ZipArchive.openExisting(path: position.path);
        return ArchivePluginReader(zipArchive);
      }catch(_){
        throw InvalidPluginException();
      }
    }else if(position is Directory){
      return DirectoryPluginReader(position);
    }else if(position is Link){
      final String target = await position.resolveSymbolicLinks();
      FileSystemEntityType targetType = await FileSystemEntity.type(target);
      if(targetType == FileSystemEntityType.file){
        return _getFSReader(File(target));
      }else if (targetType == FileSystemEntityType.directory){
        return _getFSReader(Directory(target));
      }
    }
    throw InvalidPluginException();
  }

  Future<PluginReader> _getBundleReader(String key) async{
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final Set<String> list = manifest.listAssets().toSet();

    if(list.contains(key)){
      return _getBundleArchiveReader(key);
    }

    for(final String cur in list){
      if(p.posix.equals(cur, key)){
        return _getBundleArchiveReader(key);
      }
    }
    return BundlePluginReader(key);
  }

  Future<PluginReader> _getBundleArchiveReader(String key) async{
    final ByteData bundle = await rootBundle.load(key);
    final MemoryZipArchive zipArchive = await MemoryZipArchive.fromBytes(bytes: bundle.buffer.asUint8List());
    return ArchivePluginReader(zipArchive);
  }

  Future<PluginRunner> getRunner(PluginEventHandler eventHandler, [PluginReader? reader]) async{
    return PluginRunner.init(
      reader: reader ?? await getReader(),
      permission: {},
      eventHandler: eventHandler,
    );
  }

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is Plugin && runtimeType == other.runtimeType &&
    source == other.source;

  @override
  int get hashCode => source.hashCode;
}
