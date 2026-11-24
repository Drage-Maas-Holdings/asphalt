import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';

/// A photograph the driver picked, with the type the API judges it by.
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.contentType});

  final Uint8List bytes;
  final String contentType;
}

/// The phone's photograph picker and share sheet, behind a seam so the tests can fake them.
abstract class Device {
  Future<PickedPhoto?> pickPhoto();

  Future<void> sharePdf(Uint8List bytes, String filename);
}

/// The real device: image_picker for photographs and the phone's share sheet for the PDF.
class PhoneDevice implements Device {
  final _picker = ImagePicker();

  @override
  Future<PickedPhoto?> pickPhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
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
}
