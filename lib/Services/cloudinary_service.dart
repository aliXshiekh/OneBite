import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  static const String _cloudName = 'du2kfmufk';
  static const String _uploadPreset = 'profile_pictures';

  static Future<String?> uploadImage(File imageFile) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final jsonData = json.decode(String.fromCharCodes(responseData));

      if (response.statusCode == 200) {
        return jsonData['secure_url']; // ✅ this is the URL you save to Firestore
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}