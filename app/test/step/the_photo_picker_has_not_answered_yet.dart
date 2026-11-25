import 'dart:async';

import 'package:asphalt/device.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_device.dart';

/// Usage: the photo picker has not answered yet
Future<void> thePhotoPickerHasNotAnsweredYet(WidgetTester tester) async {
  fakeDevice.pickGate = Completer<PickedPhoto?>();
}
