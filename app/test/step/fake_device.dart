import 'dart:typed_data';

import 'package:asphalt/device.dart';

import 'fake_api.dart';

/// The phone the scenarios talk to. A Given step sets it up and `the app starts` uses it.
late FakeDevice fakeDevice;

/// A device that never touches the phone. It offers one small photograph to pick and
/// records a share.
class FakeDevice implements Device {
  FakeDevice()
    : photo = PickedPhoto(
        bytes: Uint8List.fromList(tinyPng),
        contentType: 'image/png',
      );

  PickedPhoto? photo;
  Uint8List? shared;
  String? sharedName;

  @override
  Future<PickedPhoto?> pickPhoto() async => photo;

  @override
  Future<void> sharePdf(Uint8List bytes, String filename) async {
    shared = bytes;
    sharedName = filename;
  }
}
