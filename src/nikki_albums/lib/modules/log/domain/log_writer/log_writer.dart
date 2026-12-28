
export "multi_log_writer.dart";
export "console_log_writer.dart";

import "../../model/log_record.dart";


abstract class LogWriter{
  LogWriter();

  Future<void> write(LogRecord record);
}
