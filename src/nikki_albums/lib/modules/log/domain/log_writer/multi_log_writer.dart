
import "log_writer.dart";
import "../../model/log_record.dart";


class MultiLogWriter extends LogWriter{
  final List<LogWriter> writers;

  MultiLogWriter(this.writers);

  @override
  Future<void> write(LogRecord record){
    return Future.wait(writers.map((LogWriter writer) async{
      return await writer.write(record);
    }));
  }
}
