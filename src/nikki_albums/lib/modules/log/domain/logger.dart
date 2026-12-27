
import "log_writer/log_writer.dart";
import "../model/log_level.dart";
import "../model/log_record.dart";

import "package:flutter/foundation.dart";
import "dart:async";


const String _rootToken = "root";

class Logger{
  final LogLevel level;
  final LogWriter? writer;

  Logger({
    required this.level,
    this.writer,
  }){
    _root = NamedLogger(this, _rootToken);
  }

  late NamedLogger _root;
  final StreamController<LogRecord> _streamController = StreamController<LogRecord>.broadcast();
  final StreamController<Object?> _errorStreamController = StreamController<Object?>.broadcast();

  Stream<LogRecord> get event => _streamController.stream;
  Stream<Object?> get recordErrorEvent => _errorStreamController.stream;

  void record(LogRecord record){
    if(kReleaseMode){
      if(record.level.id >= level.id){
        _record(record);
      }
    }else{
      _record(record);
    }
  }

  void _record(LogRecord record) async{
    try{
      _streamController.add(record);
      await writer?.write(record);
    }catch(e){
      _errorStreamController.add(e);
    }
  }

  NamedLogger get root => _root;

  NamedLogger operator [](String name){
    if(name == _rootToken){
      return _root;
    }
    return NamedLogger(this, name);
  }

  NamedLogger named(String name){
    return this[name];
  }
}

class NamedLogger{
  final Logger logger;
  final String name;

  const NamedLogger(this.logger, this.name);

  Stream<LogRecord> get event => logger.event.where((LogRecord record){
    return record.name == name;
  });

  void log(LogLevel level, String message, {LogFields? fields}){
    return logger.record(LogRecord(
      time: DateTime.timestamp(),
      level: level,
      message: message,
      name: name,
      fields: fields,
    ));
  }

  void debug(String message, {LogFields? fields}){
    return log(.debug, message, fields: fields);
  }

  void info(String message, {LogFields? fields}){
    return log(.info, message, fields: fields);
  }

  void fine(String message, {LogFields? fields}){
    return log(.fine, message, fields: fields);
  }

  void warn(String message, {LogFields? fields}){
    return log(.warn, message, fields: fields);
  }

  void error(String message, {LogFields? fields}){
    return log(.error, message, fields: fields);
  }

  void critical(String message, {LogFields? fields}){
    return log(.critical, message, fields: fields);
  }

  void exception(Object? error, StackTrace? stackTrace, {String message = "", LogFields? fields}){
    return logger.record(LogRecord(
      time: DateTime.timestamp(),
      level: .exception,
      message: message,
      name: name,
      fields: fields,
      error: error,
      stackTrace: stackTrace
    ));
  }
}
