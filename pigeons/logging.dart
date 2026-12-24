// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    // dart
    dartOut: 'lib/src/pigeons/logging.g.dart',
    dartOptions: DartOptions(ignoreLints: false),
    dartPackageName: 'logging',
    // kotkin
    kotlinOut: 'android/src/main/kotlin/me/heyteacher/flutter_antplus/logging/pigeons/Logging.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'me.heyteacher.flutter_antplus.logging.pigeons',
    ),
  ),
)
enum AntplusLogLevel { verbose, debug, info, warning, error }

class AntplusLogData {
  const new({required this.level, required this.tag, required this.message});
  final AntplusLogLevel level;
  final String tag;
  final String message;
}

@HostApi()
abstract class LoggingHostApi {
  Stream<AntplusLogData> onLogData();
}
