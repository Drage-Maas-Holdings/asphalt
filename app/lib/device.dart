import 'dart:typed_data';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

/// A photograph the driver picked, with the type the API judges it by.
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.contentType});

  final Uint8List bytes;
  final String contentType;
}

/// Where a photograph comes from.
enum PhotoSource { camera, gallery }

/// Why the phone cannot say where it is.
enum LocationProblem {
  /// The driver refused the app location access.
  refused,

  /// Location is switched off on the phone.
  off,
}

/// The phone could not say where it is, and [problem] says why.
class LocationUnavailable implements Exception {
  const LocationUnavailable(this.problem);

  final LocationProblem problem;
}

/// The phone's photograph picker, location and share sheet, behind a seam so the tests can
/// fake them.
abstract class Device {
  /// A photograph from [source], at most 2048 px on its longest side.
  Future<PickedPhoto?> pickPhoto(PhotoSource source);

  Future<void> sharePdf(Uint8List bytes, String filename);

  /// Opens [bytes] in an in-app preview, titled [filename].
  Future<void> viewPdf(BuildContext context, Uint8List bytes, String filename);

  /// Where the phone is now, or [LocationUnavailable] when it cannot say.
  Future<LatLng> locate();

  /// The address of [point], or null when the geocoder finds none.
  Future<String?> addressAt(LatLng point);
}

/// The real device: image_picker for photographs, geolocator for the position, Android's
/// geocoder for addresses, and the phone's share sheet for the PDF.
class PhoneDevice implements Device {
  final _picker = ImagePicker();

  @override
  Future<PickedPhoto?> pickPhoto(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final contentType =
        file.mimeType ??
        (file.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
    return PickedPhoto(bytes: bytes, contentType: contentType);
  }

  @override
  Future<void> sharePdf(Uint8List bytes, String filename) =>
      Printing.sharePdf(bytes: bytes, filename: filename);

  @override
  Future<void> viewPdf(BuildContext context, Uint8List bytes, String filename) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(filename)),
          body: PdfPreview(
            build: (_) => bytes,
            allowSharing: false,
            allowPrinting: false,
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
          ),
        ),
      ),
    );
  }

  @override
  Future<LatLng> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationUnavailable(LocationProblem.off);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const LocationUnavailable(LocationProblem.refused);
      }
      final position = await Geolocator.getCurrentPosition();
      return LatLng(position.latitude, position.longitude);
    } on LocationUnavailable {
      rethrow;
    } on Object {
      // A timeout or a platform exception: the phone could not say where it is.
      throw const LocationUnavailable(LocationProblem.off);
    }
  }

  @override
  Future<String?> addressAt(LatLng point) async {
    final placemarks = await Geocoding().placemarkFromCoordinates(
      point.latitude,
      point.longitude,
    );
    if (placemarks.isEmpty) return null;
    final placemark = placemarks.first;
    final parts = [
      placemark.street,
      placemark.subLocality,
      placemark.locality,
    ].whereType<String>().where((part) => part.trim().isNotEmpty).toList();
    if (parts.isEmpty) return null;
    return parts.join(', ');
  }
}
