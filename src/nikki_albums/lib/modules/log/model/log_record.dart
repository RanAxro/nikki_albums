
import "log_level.dart";


typedef LogFields = Map<String, dynamic>;

class LogRecord{
  final DateTime time;
  final LogLevel level;
  final String name;
  final String message;
  final LogFields? fields;
  final Object? error;
  final StackTrace? stackTrace;

  const LogRecord({
    required this.time,
    required this.level,
    required this.name,
    required this.message,
    this.fields,
    this.error,
    this.stackTrace,
  });
}
