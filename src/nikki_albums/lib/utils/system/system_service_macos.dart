import 'dart:io';
import 'package:archive/archive_io.dart';
import '../path.dart';
import 'system_service.dart';

class MacOsSystemServices implements SystemServices {
  @override
  (int, int) getScreenSize() {
    // Basic stub, can be implemented using bitsdojo_window or window_manager if needed
    return (1920, 1080);
  }

  @override
  void doTopWindow(bool isTop, {int? hwnd}) {
    // Not implemented for macOS yet
  }

  @override
  void toForeground() {
    // Not implemented for macOS yet
  }

  @override
  List<int> getAllWindowHandle() {
    return [];
  }

  @override
  Path? getDesktopPath() {
    final home = Platform.environment['HOME'];
    if (home != null) {
      return Path('$home/Desktop');
    }
    return null;
  }

  @override
  (int, int, int) getDiskFreeSpaceEx(Path path) {
    // Stub implementation, accurate values would require FFI or a package like disk_space
    // Returning dummy values for now to prevent crashes
    const int gigabyte = 1024 * 1024 * 1024;
    return (10 * gigabyte, 100 * gigabyte, 10 * gigabyte);
  }

  @override
  Future<bool> runCommandAsAdmin(List<String> commands) async {
    return false; // Stub
  }

  @override
  Future<int> compress(List<Path> paths, Path to, [void Function(double)? onProcess]) async {
    try {
      final encoder = ZipFileEncoder();
      encoder.create(to.path);
      for (final path in paths) {
        final stat = FileStat.statSync(path.path);
        if (stat.type == FileSystemEntityType.directory) {
          encoder.addDirectory(Directory(path.path));
        } else if (stat.type == FileSystemEntityType.file) {
          encoder.addFile(File(path.path));
        }
      }
      encoder.close();
      return 0;
    } catch (e) {
      return -1;
    }
  }

  @override
  Future<int> decompress(Path zipPath, Path to) async {
    try {
      final bytes = File(zipPath.path).readAsBytesSync();
      final archive = ZipDecoder().decodeBytes(bytes);
      for (final file in archive) {
        final filename = file.name;
        if (file.isFile) {
          final data = file.content as List<int>;
          File('${to.path}/$filename')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data);
        } else {
          Directory('${to.path}/$filename').createSync(recursive: true);
        }
      }
      return 0;
    } catch (e) {
      return -1;
    }
  }

  @override
  Future<int> playBk2Video(Path video) async {
    // Not implemented
    return -1;
  }

  @override
  Future<String?> getUserName() async {
    return Platform.environment['USER'];
  }

  @override
  void openExplorer() {
    Process.run('open', ['.']);
  }

  @override
  void openFileInExplorer(File file) {
    Process.run('open', ['-R', file.path]);
  }

  @override
  void openDirInExplorer(Directory dir) {
    Process.run('open', [dir.path]);
  }

  @override
  Future<void> openFileWithDialog(File file) async {
    const String script = '''
on run argv
  set targetFile to POSIX file (item 1 of argv)
  set targetApplication to choose application
  tell application "Finder" to open targetFile using targetApplication
end run
''';
    final ProcessResult result = await Process.run("osascript", <String>[
      "-e",
      script,
      file.path,
    ]);
    if (result.exitCode == 0) {
      return;
    }

    final String message = result.stderr.toString().trim();
    // AppleScript uses -128 when the user cancels a standard dialog.
    if (message.contains("(-128)")) {
      return;
    }

    throw ProcessException(
      "osascript",
      <String>["-e", script, file.path],
      message,
      result.exitCode,
    );
  }
}
