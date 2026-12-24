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