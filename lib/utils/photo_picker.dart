import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Opens the gallery / file chooser and returns the picked picture, or null if the user cancelled.
/// The picture is shrunk to at most 512 x 512 and compressed first,
/// so it stays small enough to be saved on the device together with the account.
Future<Uint8List?> pickProfilePhoto() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 80,
  );
  if (file == null) return null;
  return file.readAsBytes();
}
