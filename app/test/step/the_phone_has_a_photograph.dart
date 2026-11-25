import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:asphalt/device.dart';

import 'fake_api.dart';
import 'fake_device.dart';

/// Usage: the phone has a photograph
Future<void> thePhoneHasAPhotograph(WidgetTester tester) async {
  fakeDevice.photo = PickedPhoto(
    bytes: Uint8List.fromList(tinyPng),
    contentType: 'image/png',
  );
}
