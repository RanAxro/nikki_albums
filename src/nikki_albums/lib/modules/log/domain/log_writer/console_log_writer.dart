
import "log_writer.dart";
import "../../model/log_record.dart";
import "../../model/log_level.dart";

import "package:flutter/foundation.dart";
import "dart:convert";

import "package:colorize/colorize.dart";


class ConsoleLogWriter extends LogWriter{
  LogLevel level;

  ConsoleLogWriter({
    this.level = .all,
  });

  @override
  Future<void> write(LogRecord record) async{
    if(!kDebugMode){
      return;
    }

    if(record.level.id < level.id){
      return;
    }

    final Styles style = _styles(record.level);

    color("[${_formatTime(record.time)}][${record.level.name}][${record.name}]", front: style);

    _formatPrint(record.message, _messageTag, style);

    if(record.fields != null){
      _formatPrint(const JsonEncoder.withIndent("  ").convert(record.fields), _fieldsTag, style);
    }

    if(record.error != null){
      _formatPrint(record.error.toString(), _exceptionTag, style);
    }

    if(record.stackTrace != null){
      _formatPrint("", _stackTraceTag, style);
      debugPrintStack(stackTrace: record.stackTrace);
    }
  }
}

const String _messageTag = "[Message]";
const String _fieldsTag = "[Fields]";
const String _exceptionTag = "[Exception]";
const String _stackTraceTag = "[StackTrace]";

final String _prefix = " " * 10;

Styles _styles(LogLevel level){
  return switch(level){
    LogLevel.debug => .LIGHT_BLUE,
    LogLevel.info => .LIGHT_CYAN,
    LogLevel.fine => .LIGHT_GREEN,
    LogLevel.warn => .LIGHT_YELLOW,
    LogLevel.error => .LIGHT_RED,
    LogLevel.critical => .LIGHT_MAGENTA,
    LogLevel.exception => .RED,
    _ => .RESET,
  };
}

String _formatTime(DateTime time){
  final StringBuffer buffer = StringBuffer();
  buffer.write(time.hour.toString().padLeft(2, "0"));
  buffer.write(":");
  buffer.write(time.minute.toString().padLeft(2, "0"));
  buffer.write(":");
  buffer.write(time.second.toString().padLeft(2, "0"));

  // buffer.write(" ");
  // buffer.write(time.millisecond.toString().padLeft(4, "0"));

  return buffer.toString();
}

void _formatPrint(String text, String tag, [Styles? style]){
  final List<String> lines = const LineSplitter().convert(text);
  final String tagPrefix = _prefix + " " * (tag.length + 1);

  bool first = true;
  for(final String line in lines){
    if(first){
      color("$_prefix$tag $line", front: style);
      first = false;
    }else{
      color("$tagPrefix$line", front: style);
    }
  }
}
