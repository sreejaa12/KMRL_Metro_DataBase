import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  static const String cloudName = "droj8g4es";        
  static const String uploadPreset = "kmrl_cloudinary"; 

  static Future<String?> uploadImage(File file) async {
    try {
      final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/raw/upload");

      var request = http.MultipartRequest("POST", url)
        ..fields["upload_preset"] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath("file", file.path));
      var request = http.MultipartRequest("POST", url)
        ..fields["upload_preset"] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath("file", file.path));

      var response = await request.send();
      var response = await request.send();

      if (response.statusCode == 200) {
        final resString = await response.stream.bytesToString();
        final data = jsonDecode(resString);
        return data["secure_url"]; // ✅ Public Cloudinary URL
      } else {
        print("❌ Cloudinary upload failed: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Error uploading file: $e");
      if (response.statusCode == 200) {
        final resString = await response.stream.bytesToString();
        final data = jsonDecode(resString);
        return data["secure_url"]; // ✅ Public Cloudinary URL
      } else {
        print("❌ Cloudinary upload failed: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Error uploading file: $e");
      return null;
    }
  }
  
}