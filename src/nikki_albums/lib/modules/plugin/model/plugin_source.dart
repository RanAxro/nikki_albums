
import "dart:io";

import "package:path/path.dart" as p;
import "package:freezed_annotation/freezed_annotation.dart";

part "plugin_source.freezed.dart";


@freezed
sealed class PluginSource with _$PluginSource{
  @Freezed(equal: false)
  const factory PluginSource.fs(FileSystemEntity position) = PluginSource_FS;
  const factory PluginSource.bundle(String key) = PluginSource_Bundle;
  // const factory PluginSource.network() = PluginSource_Network;
}

// ignore: camel_case_types
class PluginSource_FS implements PluginSource{
  const PluginSource_FS(this.position);

  final FileSystemEntity position;

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is PluginSource_FS && runtimeType == other.runtimeType &&
    p.equals(position.path, other.position.path);

  @override
  int get hashCode => p.hash(position.path);
}
