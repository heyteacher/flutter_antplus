import 'dart:async' show unawaited;

import 'package:flutter_antplus/antplus_logging.dart';
import 'package:flutter_antplus_demo/src/app.dart';
import 'package:flutter_heyteacher_logger/flutter_heyteacher_logger.dart'
    show LoggerViewModel;
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart' show WakelockPlus;

/// The main entry point for the Flutter ANT+ demo application.
///
/// Initializes dependencies, hooks up the native logging listeners, prevents
/// screen sleep (wakelock) during sensor streaming, and mounts the root
/// app widget.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LoggerViewModel.instance.initialize(
    clearTemporaryLogToDateTime: DateTime.now().subtract(
      const Duration(minutes: 5),
    ),
  );
  AntplusLogging.instance.initLog();
  unawaited(WakelockPlus.enable());
  runApp(const App());
}
