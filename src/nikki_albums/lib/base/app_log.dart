
import "package:nikki_albums/modules/log/domain/logger.dart";
import "package:nikki_albums/modules/log/domain/log_writer/log_writer.dart";


// ignore: non_constant_identifier_names
final Logger AppLogger = Logger(
  level: .info,
  writer: MultiLogWriter(<LogWriter>[
    ConsoleLogWriter(),
  ]),
);
