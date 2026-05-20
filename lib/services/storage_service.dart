import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class StorageService {
  static StorageService? _instance;

  static const String _cloudName = 'default';
  static const String _uploadPreset = 'elearning_unsigned';

  StorageService._();

  static StorageService get instance {
    _instance ??= StorageService._();
    return _instance!;
  }

  Future<String?> uploadImage({required String filePath, String folder = 'elearning'}) async {
    if (_cloudName == 'default') {
      debugPrint('Cloudinary not configured - using placeholder');
      return 'https://via.placeholder.com/400x300.png?text=Course+Image';
    }
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = folder;
      final file = File(filePath);
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['secure_url'] as String;
      }
    } catch (e) {
      debugPrint('Upload image error: $e');
    }
    return null;
  }

  Future<String?> uploadVideo({required String filePath, String folder = 'elearning/videos'}) async {
    if (_cloudName == 'default') {
      return 'https://sample-videos.com/video321/mp4/720/big_buck_bunny_720p_1mb.mp4';
    }
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/video/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = folder;
      final file = File(filePath);
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['secure_url'] as String;
      }
    } catch (e) {
      debugPrint('Upload video error: $e');
    }
    return null;
  }

  Future<String?> uploadPdf({required String filePath, String folder = 'elearning/documents'}) async {
    if (_cloudName == 'default') {
      return 'https://www.w3.org/WAI/WCAG21/Techniques/pdf/img/table-word.pdf';
    }
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/raw/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = folder;
      final file = File(filePath);
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['secure_url'] as String;
      }
    } catch (e) {
      debugPrint('Upload PDF error: $e');
    }
    return null;
  }

  /// Upload a profile photo and return the URL.
  /// Since we don't have image_picker integrated, this returns a placeholder URL
  /// for demo purposes. In production, integrate image_picker and call uploadImage.
  Future<String?> uploadProfilePhoto() async {
    // Placeholder for profile photo upload
    // In production: use image_picker to pick image, then call uploadImage
    debugPrint('Profile photo upload - using placeholder');
    return 'https://ui-avatars.com/api/?name=User&background=6C63FF&color=fff&size=256';
  }
}
