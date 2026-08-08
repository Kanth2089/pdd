import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/constants/api_config.dart';
import '../domain/book_model.dart';

class BooksService {
  final Dio _dio = Dio();

  // File Uploading utility to upload files to PHP server
  Future<String> saveUploadedFile({
    String? sourcePath,
    Uint8List? sourceBytes,
    required String fileName,
    required String folderName,
  }) async {
    try {
      MultipartFile multipartFile;
      if (kIsWeb) {
        if (sourceBytes != null) {
          multipartFile = MultipartFile.fromBytes(sourceBytes, filename: fileName);
        } else {
          throw Exception("Bytes must be provided for file saving on Web");
        }
      } else {
        if (sourcePath != null && sourcePath.isNotEmpty) {
          multipartFile = await MultipartFile.fromFile(sourcePath, filename: fileName);
        } else if (sourceBytes != null) {
          multipartFile = MultipartFile.fromBytes(sourceBytes, filename: fileName);
        } else {
          throw Exception("No valid file source (path or bytes) provided");
        }
      }

      FormData formData = FormData.fromMap({
        'file': multipartFile,
        'folder': folderName,
      });

      final response = await _dio.post(
        '${ApiConfig.baseUrl}/upload.php',
        data: formData,
      );

      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          return resData['url']; // Returns relative path: uploads/books/12345_name.pdf
        } else {
          throw Exception(resData['message'] ?? 'Failed to upload file to server');
        }
      } else {
        throw Exception('Server returned status code ${response.statusCode}');
      }
    } catch (e) {
      print("Error uploading file to server: $e");
      rethrow;
    }
  }

  // Retrieve absolute path from relative stored path
  Future<String> getAbsolutePath(String relativePath) async {
    String path = relativePath.trim().replaceAll('\\', '/');

    // If it contains a reference to the htdocs/studyapp server folder, extract the relative path
    if (path.contains('htdocs/studyapp/')) {
      final parts = path.split('htdocs/studyapp/');
      if (parts.length > 1) {
        path = parts[1];
      }
    } else if (path.contains('htdocs/')) {
      final parts = path.split('htdocs/');
      if (parts.length > 1) {
        path = parts[1];
      }
    }

    // Remove leading slash if any
    if (path.startsWith('/')) {
      path = path.substring(1);
    }

    if (path.startsWith('http://') || path.startsWith('https://') || path.startsWith('data:')) {
      return path;
    }
    if (path.isNotEmpty && !path.contains(':/')) {
      final serverBase = ApiConfig.baseUrl.replaceAll('/api', '');
      return '$serverBase/$path';
    }
    final appDir = await getApplicationDocumentsDirectory();
    return p.join(appDir.path, path);
  }

  // Initialize books (noop in shared DB mode)
  Future<void> initializeBooks() async {}

  // Fetch all books from PHP API
  Future<List<BookModel>> getBooks() async {
    try {
      final response = await _dio.get('${ApiConfig.baseUrl}/books.php');
      if (response.statusCode == 200) {
        final resData = response.data;
        if (resData['status'] == 'success') {
          final List<dynamic> list = resData['books'];
          return list.map((json) {
            final categoryRaw = (json['category'] ?? '').toString();
            String examType = 'Other';
            String subject = categoryRaw.isEmpty ? 'General' : categoryRaw;
            String coverUrl = '';
            
            if (categoryRaw.contains('/')) {
              final parts = categoryRaw.split('/');
              final examTypeRaw = parts[0].toLowerCase();
              subject = parts[1];
              if (parts.length > 2) {
                coverUrl = parts.sublist(2).join('/');
              }
              
              if (examTypeRaw.contains('constable')) {
                examType = 'Police Constable';
              } else if (examTypeRaw.contains('si')) {
                examType = 'Police SI';
              } else if (examTypeRaw.contains('police')) {
                examType = 'Police SI';
              } else if (examTypeRaw.contains('group')) {
                examType = 'Groups';
              } else if (examTypeRaw.contains('bank')) {
                examType = 'Banking';
              } else if (examTypeRaw.contains('railway')) {
                examType = 'Railway';
              } else if (examTypeRaw.contains('ssc')) {
                examType = 'SSC';
              } else if (examTypeRaw.contains('upsc')) {
                examType = 'UPSC';
              }
            } else {
              // Legacy decoding
              final categoryLower = categoryRaw.toLowerCase();
              if (categoryLower.contains('police')) {
                examType = 'Police SI';
              } else if (categoryLower.contains('group')) {
                examType = 'Groups';
              } else if (categoryLower.contains('bank')) {
                examType = 'Banking';
              } else if (categoryLower.contains('railway')) {
                examType = 'Railway';
              }
            }

            final categoryLower = categoryRaw.toLowerCase();
            return BookModel(
              id: json['id'].toString(),
              title: json['book_name'] ?? 'Untitled Book',
              author: 'Reference Material',
              category: categoryLower.contains('school') ? 'School' : (categoryLower.contains('college') ? 'College' : 'Competitive'),
              examType: examType,
              subject: subject,
              description: 'Syllabus reference and preparation material.',
              coverUrl: coverUrl,
              pdfUrl: json['book_link'] ?? '',
              fileSize: '15 MB',
              uploadedAt: DateTime.now().toIso8601String(),
              chapters: [],
              isFavorite: false,
              isDownloaded: false,
            );
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print("Error fetching books from backend: $e");
      return [];
    }
  }

  // Admin: Add or update a book via PHP API
  Future<void> addBook(BookModel book) async {
    try {
      // Pack examType, subject, and coverUrl into the category field separated by slashes
      final categoryValue = '${book.examType.toLowerCase()}/${book.subject}/${book.coverUrl}';
      
      await _dio.post(
        '${ApiConfig.baseUrl}/books.php',
        data: {
          'category': categoryValue,
          'book_name': book.title,
          'book_link': book.pdfUrl,
        },
      );
    } catch (e) {
      print("Error adding book: $e");
      rethrow;
    }
  }

  // Admin: Delete a book via PHP API
  Future<void> deleteBook(String bookId) async {
    try {
      await _dio.delete(
        '${ApiConfig.baseUrl}/books.php',
        queryParameters: {'id': bookId},
      );
    } catch (e) {
      // Fallback to GET action delete if server configuration is strict on DELETE method
      try {
        await _dio.get(
          '${ApiConfig.baseUrl}/books.php',
          queryParameters: {
            'action': 'delete',
            'id': bookId,
          },
        );
      } catch (err) {
        print("Error deleting book: $err");
        rethrow;
      }
    }
  }

  // Toggle favorite
  Future<void> toggleFavorite(String bookId, bool isFavorite) async {}
}
