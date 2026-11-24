import 'dart:typed_data';

import 'package:asphalt/device.dart';

/// A device that never touches the phone. It has no photograph to pick and records a share.
class FakeDevice implements Device {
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
