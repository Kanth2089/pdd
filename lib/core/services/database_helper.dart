import 'dart:async';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../../features/books/domain/book_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDB('studytime.db');
    
    // Ensure books table exists (covers cases where DB existed without it)
    await _database!.execute('''
      CREATE TABLE IF NOT EXISTS books (
        id TEXT PRIMARY KEY,
        book_name TEXT NOT NULL,
        author TEXT NOT NULL,
        subject TEXT NOT NULL,
        category TEXT NOT NULL,
        exam_type TEXT NOT NULL,
        description TEXT NOT NULL,
        cover_image TEXT NOT NULL,
        pdf_file TEXT NOT NULL,
        file_size TEXT NOT NULL,
        uploaded_at TEXT NOT NULL,
        chapters TEXT
      )
    ''');
    
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS books (
        id TEXT PRIMARY KEY,
        book_name TEXT NOT NULL,
        author TEXT NOT NULL,
        subject TEXT NOT NULL,
        category TEXT NOT NULL,
        exam_type TEXT NOT NULL,
        description TEXT NOT NULL,
        cover_image TEXT NOT NULL,
        pdf_file TEXT NOT NULL,
        file_size TEXT NOT NULL,
        uploaded_at TEXT NOT NULL,
        chapters TEXT
      )
    ''');
  }

  // Insert or Update Book
  Future<int> saveBook(BookModel book) async {
    final db = await instance.database;
    if (db == null) return 0;
    
    final map = {
      'id': book.id,
      'book_name': book.title,
      'author': book.author,
      'subject': book.subject,
      'category': book.category,
      'exam_type': book.examType,
      'description': book.description,
      'cover_image': book.coverUrl,
      'pdf_file': book.pdfUrl,
      'file_size': book.fileSize,
      'uploaded_at': book.uploadedAt,
      'chapters': jsonEncode(book.chapters.map((c) => c.toMap()).toList()),
    };

    return await db.insert(
      'books',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get All Books
  Future<List<BookModel>> getBooks() async {
    final db = await instance.database;
    if (db == null) return [];
    final result = await db.query('books', orderBy: 'uploaded_at DESC');

    return result.map((json) {
      List<ChapterModel> chaptersList = [];
      if (json['chapters'] != null && (json['chapters'] as String).isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(json['chapters'] as String);
          chaptersList = decoded.map((c) => ChapterModel.fromMap(Map<String, dynamic>.from(c))).toList();
        } catch (e) {
          debugPrint("Error parsing chapters: $e");
        }
      }

      return BookModel(
        id: json['id'] as String,
        title: json['book_name'] as String,
        author: json['author'] as String,
        subject: json['subject'] as String,
        category: json['category'] as String,
        examType: json['exam_type'] as String,
        description: json['description'] as String,
        coverUrl: json['cover_image'] as String,
        pdfUrl: json['pdf_file'] as String,
        fileSize: (json['file_size'] ?? 'Unknown') as String,
        uploadedAt: json['uploaded_at'] as String,
        chapters: chaptersList,
        isFavorite: false,
        isDownloaded: true,
      );
    }).toList();
  }

  // Delete Book
  Future<int> deleteBook(String id) async {
    final db = await instance.database;
    if (db == null) return 0;
    return await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get Book by ID
  Future<BookModel?> getBook(String id) async {
    final db = await instance.database;
    if (db == null) return null;
    final maps = await db.query(
      'books',
      columns: [
        'id',
        'book_name',
        'author',
        'subject',
        'category',
        'exam_type',
        'description',
        'cover_image',
        'pdf_file',
        'file_size',
        'uploaded_at',
        'chapters'
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      final json = maps.first;
      List<ChapterModel> chaptersList = [];
      if (json['chapters'] != null && (json['chapters'] as String).isNotEmpty) {
        try {
          final List<dynamic> decoded = jsonDecode(json['chapters'] as String);
          chaptersList = decoded.map((c) => ChapterModel.fromMap(Map<String, dynamic>.from(c))).toList();
        } catch (e) {
          debugPrint("Error parsing chapters: $e");
        }
      }

      return BookModel(
        id: json['id'] as String,
        title: json['book_name'] as String,
        author: json['author'] as String,
        subject: json['subject'] as String,
        category: json['category'] as String,
        examType: json['exam_type'] as String,
        description: json['description'] as String,
        coverUrl: json['cover_image'] as String,
        pdfUrl: json['pdf_file'] as String,
        fileSize: (json['file_size'] ?? 'Unknown') as String,
        uploadedAt: json['uploaded_at'] as String,
        chapters: chaptersList,
      );
    } else {
      return null;
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db?.close();
  }
}
