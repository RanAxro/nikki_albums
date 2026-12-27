
enum LogLevel{
  all(0),
  debug(1),
  info(2),
  fine(3),
  warn(4),
  error(5),
  critical(6),
  exception(7),
  off(255);

  final int id;
  const LogLevel(this.id);
}