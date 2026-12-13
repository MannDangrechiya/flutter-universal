/// Severity levels for [AppLogger], ordered from most to least verbose.
enum LogLevel {
  /// Fine-grained diagnostic messages.
  debug,

  /// Routine operational messages.
  info,

  /// Potentially problematic situations.
  warn,

  /// Error events that may require attention.
  error,
}

/// Simple structured logger with level filtering and an injectable sink.
///
/// Static convenience methods ([AppLogger.info], [AppLogger.error], ...)
/// delegate to a shared default instance whose sink and level can be
/// changed via [AppLogger.setDefaultSink] and [AppLogger.setDefaultLevel].
/// Tests can inject a recording sink instead of capturing `print` output.
///
/// ```dart
/// final lines = <String>[];
/// AppLogger.setDefaultSink(lines.add);
/// AppLogger.info('started');
/// ```
class AppLogger {
  /// Creates a logger emitting lines to [sink] when they meet [minLevel].
  ///
  /// When [sink] is omitted, lines are written to the console via `print`.
  AppLogger({this.minLevel = LogLevel.debug, void Function(String line)? sink})
      : _sink = sink ?? _printSink;

  static void _printSink(String line) {
    // ignore: avoid_print
    print(line);
  }

  static final AppLogger _default = AppLogger();

  /// Replaces the sink of the shared default instance.
  static void setDefaultSink(void Function(String line) sink) {
    _default._sink = sink;
  }

  /// Changes the minimum level of the shared default instance.
  static void setDefaultLevel(LogLevel level) {
    _default.minLevel = level;
  }

  /// The minimum [LogLevel] that will be emitted.
  LogLevel minLevel;

  void Function(String line)? _sink;

  void _log(LogLevel level, String message, String tag, Object? error) {
    if (level.index < minLevel.index) return;
    final suffix = error != null ? ' ($error)' : '';
    _sink?.call('[$tag][${level.name.toUpperCase()}] $message$suffix');
  }

  /// Logs an informational message through the shared default instance.
  static void info(String message, {String tag = 'APP'}) =>
      _default._log(LogLevel.info, message, tag, null);

  /// Logs an error message through the shared default instance.
  static void error(String message, {Object? error, String tag = 'APP'}) =>
      _default._log(LogLevel.error, message, tag, error);

  /// Logs a debug message through the shared default instance.
  static void debug(String message, {String tag = 'APP'}) =>
      _default._log(LogLevel.debug, message, tag, null);

  /// Logs a warning message through the shared default instance.
  static void warn(String message, {String tag = 'APP'}) =>
      _default._log(LogLevel.warn, message, tag, null);
}

/// Instance-level logging methods on [AppLogger].
///
/// Dart does not allow static and instance members with the same name in one
/// class, so the per-instance API lives in this extension while the static
/// convenience API stays on [AppLogger] itself.
extension AppLoggerSink on AppLogger {
  /// Logs a debug-level message.
  void debug(String message, {String tag = 'APP'}) =>
      _log(LogLevel.debug, message, tag, null);

  /// Logs an informational message.
  void info(String message, {String tag = 'APP'}) =>
      _log(LogLevel.info, message, tag, null);

  /// Logs a warning message.
  void warn(String message, {String tag = 'APP'}) =>
      _log(LogLevel.warn, message, tag, null);

  /// Logs an error message, optionally with an accompanying [error].
  void error(String message, {Object? error, String tag = 'APP'}) =>
      _log(LogLevel.error, message, tag, error);
}
