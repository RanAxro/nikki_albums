
import "../../model/log_record.dart";


abstract class LogWriter{
  LogWriter();

  Future<void> write(LogRecord record);
}