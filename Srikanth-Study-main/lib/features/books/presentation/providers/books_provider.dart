import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../data/books_service.dart';
import '../../domain/book_model.dart';

class BooksProvider extends ChangeNotifier {
  final BooksService _booksService = BooksService();

  List<BookModel> _allBooks = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  String _selectedCategory = 'All';
  String _selectedExamType = 'All';
  String _searchQuery = '';

  List<BookModel> get allBooks => _allBooks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get selectedExamType => _selectedExamType;
  String get searchQuery => _searchQuery;

  List<BookModel> get filteredBooks {
    return _allBooks.where((book) {
      final matchesCategory = _selectedCategory == 'All' || 
          book.category.toLowerCase() == _selectedCategory.toLowerCase();
      
      final matchesExamType = _selectedExamType == 'All' || 
          book.examType.toLowerCase() == _selectedExamType.toLowerCase();
          
      final query = _searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.subject.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);

      return matchesCategory && matchesExamType && matchesSearch;
    }).toList();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedExamType(String examType) {
    _selectedExamType = examType;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Fetch books
  Future<void> fetchBooks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _allBooks = await _booksService.getBooks();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin add or update book
  Future<void> saveBook(BookModel book) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _booksService.addBook(book);
      await fetchBooks();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin: delete book
  Future<void> deleteBook(String bookId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _booksService.deleteBook(bookId);
      await fetchBooks();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Copy local files
  Future<String> saveFile({
    String? sourcePath,
    Uint8List? sourceBytes,
    required String fileName,
    required String folderName,
  }) async {
    return await _booksService.saveUploadedFile(
      sourcePath: sourcePath,
      sourceBytes: sourceBytes,
      fileName: fileName,
      folderName: folderName,
    );
  }

  // Get absolute path
  Future<String> getAbsolutePath(String relativePath) async {
    return await _booksService.getAbsolutePath(relativePath);
  }
}
