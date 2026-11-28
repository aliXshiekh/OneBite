import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Picks an image and uploads it to Cloudinary (unsigned preset).
/// Works on mobile and web because it only uses bytes.
class ImageUpload {
  ImageUpload._();

  static const _cloudName = 'du2kfmufk';
  static const _preset = 'profile_pictures';
  static final _picker = ImagePicker();

  /// Opens the gallery, uploads the chosen image and returns its https URL.
  /// Returns null if the user cancelled. Throws a readable message on failure.
  static Future<String?> pickAndUpload() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final req =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
            ),
          )
          ..fields['upload_preset'] = _preset
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: file.name.isEmpty ? 'upload.jpg' : file.name,
            ),
          );
    final res = await http.Response.fromStream(await req.send());
    if (res.statusCode != 200) {
      throw 'Image upload failed (${res.statusCode})';
    }
    return (jsonDecode(res.body) as Map<String, dynamic>)['secure_url']
        as String;
  }
}
