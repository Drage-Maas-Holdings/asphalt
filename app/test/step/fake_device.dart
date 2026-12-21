import 'dart:async';
import 'dart:typed_data';

import 'package:asphalt/device.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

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
  Uint8List? shown;
  String? shownName;

  /// Where the phone is, unless [locationProblem] is set.
  LatLng position = const LatLng(-26.1450, 28.0410);

  /// The address every lookup finds. Null means the geocoder finds none.
  String? address;

  /// When set, the phone cannot say where it is.
  LocationProblem? locationProblem;

  /// Every point the app asked the geocoder about, in order.
  final askedPoints = <LatLng>[];

  /// How many times the picker was opened.
  int pickCount = 0;

  /// The source the app last asked the picker for.
  PhotoSource? lastSource;

  /// When set, the picker waits for this answer instead of giving `photo` at once.
  Completer<PickedPhoto?>? pickGate;

  @override
  Future<PickedPhoto?> pickPhoto(PhotoSource source) async {
    pickCount++;
    lastSource = source;
    final gate = pickGate;
    if (gate != null) return gate.future;
    return photo;
  }

  @override
  Future<void> sharePdf(Uint8List bytes, String filename) async {
    shared = bytes;
    sharedName = filename;
  }

  @override
  Future<void> viewPdf(
    BuildContext context,
    Uint8List bytes,
    String filename,
  ) async {
    shown = bytes;
    shownName = filename;
  }

  @override
  Future<LatLng> locate() async {
    final problem = locationProblem;
    if (problem != null) throw LocationUnavailable(problem);
    return position;
  }

  @override
  Future<String?> addressAt(LatLng point) async {
    askedPoints.add(point);
    return address;
  }
}
