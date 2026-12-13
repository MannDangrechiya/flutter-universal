import 'package:test/test.dart';

import 'package:dart_core_toolkit/dart_core_toolkit.dart';

/// Records every emitted line so tests never rely on capturing `print`.
class RecordingSink {
  final lines = <String>[];

  void call(String line) => lines.add(line);
}

void main() {
  group('LogLevel', () {
    test('is ordered from verbose to severe', () {
      expect(LogLevel.debug.index, lessThan(LogLevel.info.index));
      expect(LogLevel.info.index, lessThan(LogLevel.warn.index));
      expect(LogLevel.warn.index, lessThan(LogLevel.error.index));
    });
  });

  group('AppLogger instance with injected sink', () {
    test('emits info lines with tag and level', () {
      final sink = RecordingSink();
      AppLogger(minLevel: LogLevel.debug, sink: sink.call)
          .info('hello', tag: 'T');
      expect(sink.lines, ['[T][INFO] hello']);
    });

    test('error appends the accompanying error object', () {
      final sink = RecordingSink();
      final err = StateError('bad');
      AppLogger(minLevel: LogLevel.debug, sink: sink.call)
          .error('failed', error: err);
      expect(
          sink.lines.single, contains('[APP][ERROR] failed (Bad state: bad)'));
    });

    test('debug and warn emit through the sink', () {
      final sink = RecordingSink();
      final logger = AppLogger(minLevel: LogLevel.debug, sink: sink.call);
      logger.debug('d');
      logger.warn('w');
      expect(sink.lines, ['[APP][DEBUG] d', '[APP][WARN] w']);
    });

    test('level filtering hides lines below minLevel', () {
      final sink = RecordingSink();
      final logger = AppLogger(minLevel: LogLevel.warn, sink: sink.call);
      logger.debug('hidden');
      logger.info('hidden too');
      logger.warn('shown');
      logger.error('shown as well');
      expect(sink.lines, ['[APP][WARN] shown', '[APP][ERROR] shown as well']);
    });

    test('changing minLevel at runtime changes filtering', () {
      final sink = RecordingSink();
      final logger = AppLogger(minLevel: LogLevel.error, sink: sink.call);
      logger.info('hidden');
      logger.minLevel = LogLevel.debug;
      logger.info('now visible');
      expect(sink.lines, ['[APP][INFO] now visible']);
    });

    test('tags are customizable per call', () {
      final sink = RecordingSink();
      AppLogger(minLevel: LogLevel.debug, sink: sink.call)
          .warn('check', tag: 'NET');
      expect(sink.lines.single, startsWith('[NET][WARN]'));
    });
  });

  group('AppLogger static defaults', () {
    test('static methods delegate to the default instance', () {
      final sink = RecordingSink();
      AppLogger.setDefaultSink(sink.call);
      AppLogger.setDefaultLevel(LogLevel.debug);
      addTearDown(() => AppLogger.setDefaultLevel(LogLevel.debug));

      AppLogger.debug('a');
      AppLogger.info('b');
      AppLogger.warn('c');
      AppLogger.error('d', error: 'e-obj');
      expect(
        sink.lines,
        [
          '[APP][DEBUG] a',
          '[APP][INFO] b',
          '[APP][WARN] c',
          '[APP][ERROR] d (e-obj)',
        ],
      );
    });

    test('setDefaultLevel filters below the threshold', () {
      final sink = RecordingSink();
      AppLogger.setDefaultSink(sink.call);
      AppLogger.setDefaultLevel(LogLevel.error);
      addTearDown(() => AppLogger.setDefaultLevel(LogLevel.debug));

      AppLogger.info('hidden');
      AppLogger.error('kept');
      expect(sink.lines, ['[APP][ERROR] kept']);
    });
  });
}
