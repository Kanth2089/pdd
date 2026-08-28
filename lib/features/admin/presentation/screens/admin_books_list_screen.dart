import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../books/domain/book_model.dart';
import '../../../books/presentation/providers/books_provider.dart';
import '../../../books/presentation/screens/book_pdf_viewer_screen.dart';
import 'admin_add_book_screen.dart';

class AdminBooksListScreen extends StatefulWidget {
  const AdminBooksListScreen({super.key});

  @override
  State<AdminBooksListScreen> createState() => _AdminBooksListScreenState();
}

class _AdminBooksListScreenState extends State<AdminBooksListScreen> {
  String _appDocDirPath = '';

  @override
  void initState() {
    super.initState();
    _getAppDocDir();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BooksProvider>(context, listen: false).fetchBooks();
    });
  }

  Future<void> _getAppDocDir() async {
    final dir = await getApplicationDocumentsDirectory();
    setState(() {
      _appDocDirPath = dir.path;
    });
  }

  Future<void> _confirmDelete(BuildContext context, BookModel book, BooksProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Delete Book",
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Are you sure you want to delete '${book.title}'? This will delete the database record, cover image, and PDF file.",
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel", style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Delete", style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await provider.deleteBook(book.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Book deleted successfully!"),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error deleting book: $e"),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Widget _buildCoverImage(String coverUrl) {
    if (coverUrl.startsWith('http://') || coverUrl.startsWith('https://')) {
      return Image.network(
        coverUrl,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.book, color: AppColors.textSecondary, size: 36),
      );
    } else if (coverUrl.isNotEmpty && _appDocDirPath.isNotEmpty) {
      final file = File(p.join(_appDocDirPath, coverUrl));
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.book, color: AppColors.textSecondary, size: 36),
      );
    }
    return const Icon(Icons.book, color: AppColors.textSecondary, size: 36);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null || user.email != 'siriyalasrikanth20@gmail.com') {
      return const Scaffold(
        body: Center(
          child: Text(
            "Access Denied: Admin privileges required.",
            style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      );
    }

    final booksProvider = Provider.of<BooksProvider>(context);
    final books = booksProvider.allBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Manage Books",
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 16),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: booksProvider.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : books.isEmpty
                ? const Center(
                    child: Text("No books registered yet.", style: TextStyle(color: AppColors.textSecondary)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: books.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final book = books[index];
                      DateTime? uploadDate;
                      if (book.uploadedAt.isNotEmpty) {
                        try {
                          uploadDate = DateTime.parse(book.uploadedAt);
                        } catch (_) {}
                      }

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(alpha: 0.01),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cover Image
                                  Container(
                                    width: 70,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: _buildCoverImage(book.coverUrl),
                                  ),
                                  const SizedBox(width: 16),
                                  // Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppColors.textPrimary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Subject: ${book.subject}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Category: ${book.category} | Exam: ${book.examType}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        if (uploadDate != null)
                                          Text(
                                            "Uploaded: ${DateFormat('dd MMM yyyy').format(uploadDate)}",
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1, color: AppColors.border),
                            // Actions Row
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => BookPdfViewerScreen(book: book),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.chrome_reader_mode_outlined, size: 18),
                                    label: const Text("Open"),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: () async {
                                      await Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => AdminAddBookScreen(bookToEdit: book),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                    label: const Text("Edit"),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton.icon(
                                    onPressed: () => _confirmDelete(context, book, booksProvider),
                                    icon: const Icon(Icons.delete_outline, size: 18),
                                    label: const Text("Delete"),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AdminAddBookScreen()),
          );
        },
      ),
    );
  }
}
