
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  static const String cloudName = "droj8g4es";         // 🔑 replace
  static const String uploadPreset = "kmrl_cloudinary";   // 🔑 replace

  static Future<String?> uploadImage(File imageFile) async {
    final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

    var request = http.MultipartRequest("POST", url)
      ..fields["upload_preset"] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath("file", imageFile.path));

    var response = await request.send();

    if (response.statusCode == 200) {
      final resString = await response.stream.bytesToString();
      final data = jsonDecode(resString);
      return data["secure_url"]; // ✅ Public URL of uploaded image
    } else {
      print("❌ Cloudinary upload failed: ${response.statusCode}");
      return null;
    }
  }
}
