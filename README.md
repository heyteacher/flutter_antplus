# flutter_antplus

[![pub package](https://img.shields.io/pub/v/flutter_antplus.svg)](https://pub.dev/packages/flutter_antplus)
[![license](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](https://github.com/heyteacher/flutter_antplus/blob/main/LICENSE)

![flutter_antplus](./example/fastlane/metadata/android/en-US/images/featureGraphic.png)

A powerful, high-performance __Flutter__ plugin for connecting to __ANT+ devices__ on Android.

It allows seamless scanning, connection, and data acquisition from multiple fitness sensors like:

- __heart rate monitors__
- __bike power meters__
- __speed/cadence sensors__

## Table of Contents
<!-- TOC -->

- [flutter_antplus](#flutter_antplus)
  - [Table of Contents](#table-of-contents)
  - [Features](#features)
    - [Heart Rate Monitor (HRM) stream](#heart-rate-monitor-hrm-stream)
    - [Bike Power Meter streams](#bike-power-meter-streams)
    - [Bike Power Meter settings](#bike-power-meter-settings)
    - [Cadence Sensor stream](#cadence-sensor-stream)
    - [Device streams](#device-streams)
    - [USB Adapter stream](#usb-adapter-stream)
    - [Logging](#logging)
  - [Requirements](#requirements)
  - [Flutter ANT+ demo](#flutter-ant-demo)
  - [Android Setup](#android-setup)
  - [Quick Start](#quick-start)
    - [Initialize Logging (Optional)](#initialize-logging-optional)
    - [Scanning and Connecting](#scanning-and-connecting)
      - [Start Scanning](#start-scanning)
      - [Connect to a Device](#connect-to-a-device)
      - [Monitor Device Connection State](#monitor-device-connection-state)
    - [Reading Sensor Data](#reading-sensor-data)
      - [Heart Rate](#heart-rate)
      - [Bike Power](#bike-power)
      - [Cadence](#cadence)
    - [Power Bike Settings](#power-bike-settings)
      - [Power Bike Settings Widgets](#power-bike-settings-widgets)
    - [USB Adapter](#usb-adapter)
  - [For developers](#for-developers)
    - [Pigeon Code Generation](#pigeon-code-generation)
  - [Credits](#credits)
  - [License](#license)

<!-- /TOC -->

## Features

### __Heart Rate Monitor (HRM)__ stream

- Real-time Heart Rate (bpm)

### __Bike Power Meter__ streams

- Real-time power (watts)
- Real-time cadence (rpm)
- Pedal balance (%)
- `Pedal Smoothness`
  - Left and roght pedal smoothness (%)
-`Torque Effectiveness`
  - Left and right torque effectiveness (%)
- Battery status
  - `NEW`, `GOOD`, `OK`, `LOW`, `CRITICAL`, `INVALID`
- Settings
  - crank length (in mm)
  - `Advanced Capabilities`
    - `4 Hertz` trasmission
    - `8 Hertz` trasmission
    - `PCO` (Platform Center Offset)
    - `Power Phase`
    - `Rider Position`
    - `Torque Barycenter`
- `Power Phase` (if supported and enabled)
  - Left and right, start and stop force angle (deg)
  - Left and right, start and stop peak force angle (deg)
- `Rider Position` (if supported and enabled)
  - `SEATED`, `TRANSITION_TO_SEATED`, `STANDING`, `TRANSITION_TO_STRANDING`
- `PCO` (if supported and enabled)
  - Right and left PCO (mm)
  - Cadence
- `Torque Barycenter`(if supported and enabled)
  - Torque barycenter Angle (deg)

### __Bike Power Meter__ settings

- crank length (in mm)
- `Advanced Capabilities`
  - `4 Hertz` trasmission
  - `8 Hertz` trasmission
  - `PCO` (Platform Center Offset)
  - `Power Phase`
  - `Rider Position`
  - `Torque Barycenter`
  
### __Cadence Sensor__ stream
  
- Real-time Cadence (rpm)

### __Device__ streams

- Start, stop and scan interface
- State monitoring (`onDeviceStateChangeStream`)
- Subscriptions status tracking (`onRequestAccessResultStream`)

### __USB Adapter__ stream

- USB Adapter state monitoring (`onUsbAdapterStateChangeStream`)

### __Logging__
  
- Integrated debug logging through the `AntplusLogging` singleton

## Requirements

- Ant+ USB Stick Receiver Adapter like [this](https://www.amazon.co.uk/s?k=Ant%2B+USB+Stick+Adapter&crid=JJ10ZB811E2K&sprefix=ant%2B+usb+stick+adapter%2Caps%2C150&ref=nb_sb_noss)

- USB C to USB adapter like [this](https://www.amazon.co.uk/s?k=usbc+to+usb+adapter&crid=158X5B00VLVEC&sprefix=usbc+to+usb+adapte%2Caps%2C158&ref=nb_sb_noss_2)
  
## Flutter ANT+ demo

The android app `Flutter ANT+ demo` demonstrates how to use the `flutter_antplus` package in a Flutter application.

The source code of the demo app is located at [example](example) folder. You can find the demo app on the [Google Play Store](https://play.google.com/store/apps/details?id=me.heyteacher.flutter_antplus_demo).

<center><a href="https://play.google.com/store/apps/details?id=me.heyteacher.flutter_antplus_demo">
  <img alt="Get it on Google Play" src="https://appure.io/badges/playstore/en.svg" height="60" />
</a></center>

## Android Setup

- Add the action `USB_DEVICE_ATTACHED`  tag (outside `<activity>`) in your `android/app/src/main/AndroidManifest.xml`:

  ```xml
    <intent-filter>
        .
        .
        <action android:name="android.hardware.usb.action.USB_DEVICE_ATTACHED" />
        <action android:name="android.hardware.usb.action.USB_DEVICE_DETACHED" />
    </intent-filter>
    <meta-data android:name="android.hardware.usb.action.USB_DEVICE_ATTACHED"
        android:resource="@xml/device_filter" />
    <meta-data android:name="android.hardware.usb.action.USB_DEVICE_DETACHED"
        android:resource="@xml/device_filter" />
  ```

- add file `android/app/src/main/res/xml/device_filter.xml` with this content:

  ```xml
  <?xml version="1.0" encoding="utf-8"?>

  <resources>
      <usb-device vendor-id="4047" product-id="4104" />
      <usb-device vendor-id="4047" product-id="4105" />
  </resources>
  ```

---

## Quick Start

A comprehensive example app can be found in [example](example).

### Initialize Logging (Optional)

It is recommended to initialize the logging interface at app startup:

```dart
import 'package:flutter_antplus/antplus_logging.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AntplusLogging.instance.initLog();
  runApp(const MyApp());
}
```

### Scanning and Connecting

Each device type has its own view model implementing the `AntplusDeviceViewModel` interface:

- `AntplusHeartrateViewModel.instance`
- `AntplusBikepowerViewModel.instance`
- `AntplusCadenceViewModel.instance`

#### Start Scanning

```dart
final hrViewModel = AntplusHeartrateViewModel.instance;

// Listen to scan results
final scanSubscription = hrViewModel.onScanResultStream.listen((device) {
  print('Found device: ${device.name} (Number: ${device.number})');
});

// Start the scan
await hrViewModel.startScan();
```

#### Connect to a Device

When a device is discovered, you can connect to it using its unique `deviceNumber`:

```dart
// Stop scan before connecting (best practice)
await hrViewModel.stopScan();

// Connect using device number
await hrViewModel.connect(device.number);
```

#### Monitor Device Connection State

```dart
final stateSubscription = hrViewModel.onDeviceStateChangeStream.listen((state) {
  print('Device state changed to: ${state.name}');
  // States: dead, closed, searching, tracking, processingRequest, unrecognized
});
```

### Reading Sensor Data

#### Heart Rate

```dart
final hrSubscription = AntplusHeartrateViewModel.instance.onHeartRateDataStream.listen((bpm) {
  print('Heart Rate: $bpm bpm');
});
```

#### Bike Power

The bike power view model offers multiple specialized telemetry streams:

```dart
final powerModel = AntplusBikepowerViewModel.instance;

// Real-time Power output in watts
powerModel.onPowerDataStream.listen((watts) {
  print('Power: $watts W');
});

// Cadence from the power meter
powerModel.onCadenceDataStream.listen((rpm) {
  print('Cadence: $rpm rpm');
});

// Left/Right Pedal Balance
powerModel.onBalanceDataStream.listen((balance) {
  print('Balance: $balance%');
});

// Pedal Smoothness
powerModel.onPedalSmoothnessDataStream.listen((data) {
  print('Smoothness - Left: ${data.leftOrCombinedPedalSmoothness}%, Right: ${data.rightPedalSmoothness}%');
});

// Torque Effectiveness
powerModel.onTorqueEffectivenessDataStream.listen((data) {
  print('Torque - Left: ${data.leftTorqueEffectiveness}%, Right: ${data.rightTorqueEffectiveness}%');
});

// Battery status of the power meter sensor
powerModel.onBatteryStatusDataStream.listen((status) {
  print('Battery Status: ${status.name}');
});

powerModel.onRightForceAngleDataStream.listen((event) { 
  print('Right Force Angle: $event');
})

powerModel.onLeftForceAngleDataStream.listen((event) {
  print('Left Force Angle: $event');
})

powerModel.onPCODataStream.listen((event){
  print('PCO: $event');
})

powerModel.onRiderPositionDataStream.listen((event)  {
  print('Rider Position: $event');
});

powerModel.onTorqueBarycenterAngleDataStream.listen((event) {
  print('Torque Barycenter Angle: $event');
})

```

#### Cadence

```dart
final cadenceSubscription = AntplusCadenceViewModel.instance.onCadenceDataStream.listen((rpm) {
  print('Cadence: $rpm rpm');
});
```

### Power Bike Settings

The Power Bike Settings to get and set are the following:

- Crank length (mm)
- Advanced capabilities:
  - 4 Hertz Transmission
  - 8 Hertz Transmission
  - PCO (Platform Center Offset)
  - Power Phase
  - Rider Position
  - Torque Barycenter

The getting is asynchronous, you need to request them from the power meter as a response you will receive it from a stream.

The setting of any parameter is asynchronous too, you will receive the new value from a stream.

Each advanced capability can be enabled or disabled if supported.
If not supported, the setting will be ignored.

```dart
// Request Crank Length 
powerModel.onCrankLengthInMmStream.listen((crankLength) {
  print('Crank Length: $crankLength mm');
});
powerModel.requestCrankLength();

// Set Crank Length, if the value is changed in the power meter the new value is sent from the stream
powerModel.setCrankLength(172.5);

// Request Advanced Capabilities
powerModel.onAdvancedCapabilitiesDataStream.listen((capabilities) {
  print('Advanced Capabilities:');
  print('  - 4Hz Transmission: ${capabilities.transmission4HzEnabled}');
  print('  - 8Hz Transmission: ${capabilities.transmission8HzEnabled}');
  print('  - PCO: ${capabilities.platformCenterOffsetEnabled}');
  print('  - Power Phase: ${capabilities.powerPhaseEnabled}');
  print('  - Rider Position: ${capabilities.riderPositionEnabled}');
  print('  - Torque Barycenter: ${capabilities.torqueBarycenterEnabled}');
});
powerModel.requestAdvancedCapabilities();

// Set Advanced Capabilities, if the values is changed in the power meter the new values is sent from the stream
powerModel.setAdvancedCapabilities(
  enable8Hz: true, 
  enablePCO: true, 
  enablePowerPhase: true, 
  enableRiderPosition: true, 
  enableTorqueBarycenter: true);
```

> [!IMPORTANT]
> Only `8 Hertz Transmission` setter is implemented and `4 Hertz Transmission` is read-only  because `4 Hertz Transmission` and `8 Hertz Transmission` are __mutually exclusive__.
>
> - When `8 Hertz Transmission` is enabled, `4 Hertz Transmission` is disabled automatically.
> - When `4 Hertz Transmission` is enabled, `8 Hertz Transmission` is disabled automatically.
>
> Advanced Capabilities can be set only if power device is connected.
>
> Advanced Capabilities must be set every connection because device forgets them after power off.

#### Power Bike Settings Widgets

The Ant+ Bike Power Settings widget shows and allows to set the crank length and advanced capabilities.

Crank length can be updated by the user with a value in range  165 mm - 167 mm with 0.5 mm step.

Each advanced capability can be enabled or disabled if supported.

```dart
AntPlusBikePowerSettings(
  crankLengthCallback: ({required crankLengthInMm}) async => showSnackBar(
    context: context,
    message:
        'crank length (mm) '
        '${FormatterHelper.doubleFormat(crankLengthInMm)}',
  ),
)
```

The Ant+ Bike Power Settings Button open a dialog containing the Ant+ Bike Power Settings widget.

```dart
AntPlusBikePowerSettingsButton(
  crankLengthCallback: ({required crankLengthInMm}) async => showSnackBar(
    context: context,
    message:
        'crank length (mm) '
        '${FormatterHelper.doubleFormat(crankLengthInMm)}',
  ),
)
```

### USB Adapter

```dart
final usbAdapterModel = AntplusUsbAdapterViewModel.instance;

usbAdapterModel.usbAdapterStateChangeStream.listen((antplusUsbAdapterState) {
  print('USB Adapter state changed to: ${antplusUsbAdapterState.name}');
  // Usb Adapter States: attached, detached, permissionNotGranted
});
```

## For developers

### Pigeon Code Generation

The pigeon definition files are located in the `pigeons/` folder. If you edit these definitions, regenerate the pigeon platform channel implementations calling:

```bash
tool/pigeon.sh
```

script which is calling the following commands:

```bash
set -e
set -x   

# Bike Power
dart run pigeon --input pigeons/bikepower.dart 

# Heart Rate
dart run pigeon --input pigeons/heartrate.dart 

# Cadence
dart run pigeon --input pigeons/cadence.dart 

# Logging
dart run pigeon --input pigeons/logging.dart 

# Device
dart run pigeon --input pigeons/device.dart 

# USB Adapter
dart run pigeon --input pigeons/usb_adapter.dart

# dart formatter
dart format .
```

## Credits

This package in Android plug-in uses [@heyteacher/j-antplus](https://github.com/heyteacher/j-antplus)
a Java Library for speaking with ANT / ANT+ devices through a USB Ant+ Stick.

## License

This project is licensed under the BSD-3-Clause License - see the [LICENSE](LICENSE) file for details.
