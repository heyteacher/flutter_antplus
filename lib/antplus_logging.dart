import 'dart:async';

import 'package:flutter_antplus/src/pigeons/logging.g.dart';
import 'package:logging/logging.dart';

/// A utility class for handling logging within the ANT+ plugin.
///
/// This class exposes a singleton instance that listens to log data events
/// emitted by the native ANT+ library side and forwards them to the Dart
/// `logging` package.
class AntplusLogging {
  new _();

  StreamSubscription<AntplusLogData>? _onLogDataStreamSubscription;

  static AntplusLogging? _instance;

  /// The singleton instance of [AntplusLogging].
  // ignore: prefer_constructors_over_static_methods
  static AntplusLogging get instance => _instance ??= AntplusLogging._();

  final LoggingHostApi _hostApi = LoggingHostApi();

  /// Initializes the log listener.
  ///
  /// Listens to native ANT+ plugin logs and forwards them to a standard
  /// [Logger] instance matching the native log tag, mapped to the
  /// corresponding Dart [Logger] level:
  /// - verbose -> finest
  /// - debug -> finer
  /// - info -> info
  /// - warning -> warning
  /// - error -> severe
  void initLog() {
    unawaited(_onLogDataStreamSubscription?.cancel());
    _onLogDataStreamSubscription = _hostApi.onLogData().listen(
      (event) => switch (event.level) {
        AntplusLogLevel.verbose => Logger(event.tag).finest(event.message),
        AntplusLogLevel.debug => Logger(event.tag).finer(event.message),
        AntplusLogLevel.info => Logger(event.tag).info(event.message),
        AntplusLogLevel.warning => Logger(event.tag).warning(event.message),
        AntplusLogLevel.error => Logger(event.tag).severe(event.message),
      },
    );
  }

  /// Disposes of the logging subscription.
  ///
  /// Cancels the subscription to native log events.
  void dispose() {
    unawaited(_onLogDataStreamSubscription?.cancel());
  }
}
