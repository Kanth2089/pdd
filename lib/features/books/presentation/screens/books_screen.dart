import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/books_provider.dart';
import '../../../../core/services/activity_logger_service.dart';
import 'book_pdf_viewer_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _searchController = TextEditingController();
  String _appDocDirPath = '';

  final List<String> _categories = ['All', 'Police', 'UPSC', 'Groups', 'Banking', 'Railway', 'SSC', 'Other Competitive Exams'];
  final List<String> _examTypes = [
    'All',
    'Police Constable',
    'Police SI',
    'Groups',
    'Banking',
    'Railway',
    'SSC',
    'UPSC',
    'Other'
  ];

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildCoverImage(String coverUrl) {
    String resolvedUrl = coverUrl;
    if (coverUrl.isNotEmpty && 
        !coverUrl.startsWith('http://') && 
        !coverUrl.startsWith('https://') && 
        !coverUrl.startsWith('data:') && 
        !coverUrl.startsWith('/') && 
        !coverUrl.contains(':\\') && 
        !coverUrl.contains(':/')) {
      final serverBase = ApiConfig.baseUrl.replaceAll('/api', '');
      resolvedUrl = '$serverBase/$coverUrl';
    }

    if (resolvedUrl.startsWith('http://') || resolvedUrl.startsWith('https://')) {
      return Image.network(
        resolvedUrl,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.book, color: AppColors.textSecondary, size: 40),
      );
    } else if (coverUrl.isNotEmpty && _appDocDirPath.isNotEmpty) {
      final file = File(p.join(_appDocDirPath, coverUrl));
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => const Icon(Icons.book, color: AppColors.textSecondary, size: 40),
      );
    }
    return const Icon(Icons.book, color: AppColors.textSecondary, size: 40);
  }

  @override
  Widget build(BuildContext context) {
    final booksProvider = Provider.of<BooksProvider>(context);
    final filtered = booksProvider.filteredBooks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Syllabus Books',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Bar & Filter Header
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search field
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  onChanged: (val) {
                    booksProvider.setSearchQuery(val);
                  },
                  decoration: InputDecoration(
                    hintText: "Search by book name or subject...",
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              booksProvider.setSearchQuery('');
                            },
                          )
                        : null,
                    fillColor: AppColors.background,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Filters Row: Exam Type dropdown
                Row(
                  children: [
                    const Text(
                      "Exam Type:",
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: booksProvider.selectedExamType,
                            dropdownColor: AppColors.surface,
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                            items: _examTypes.map((type) {
                              return DropdownMenuItem(value: type, child: Text(type));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                booksProvider.setSelectedExamType(val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Category Selector (horizontal chip list)
          Container(
            height: 48,
            color: AppColors.surface,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = booksProvider.selectedCategory.toLowerCase() == cat.toLowerCase();

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0, bottom: 8.0),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.background,
                    side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    onSelected: (val) {
                      if (val) {
                        booksProvider.setSelectedCategory(cat);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Books Cards list
          Expanded(
            child: booksProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : filtered.isEmpty
                    ? const Center(
                        child: Text(
                          "No books match the criteria.",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final book = filtered[index];
                          return Container(
                            margin: EdgeInsets.zero,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cover
                                  Container(
                                    width: 80,
                                    height: 115,
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: _buildCoverImage(book.coverUrl),
                                  ),
                                  const SizedBox(width: 16),
                                  // Info details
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
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "by ${book.author}",
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                            fontStyle: FontStyle.italic,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.surface,
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: AppColors.border),
                                          ),
                                          child: Text(
                                            "Subject: ${book.subject}",
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          book.description,
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 10),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: SizedBox(
                                            height: 32, // explicit small height
                                            child: ElevatedButton.icon(
                                              onPressed: () {
                                                // Log book open activity
                                                final userId = Provider.of<AuthProvider>(context, listen: false).currentUser?.uid ?? '0';
                                                ActivityLoggerService.logActivity(
                                                  userId: userId,
                                                  type: 'book',
                                                  action: 'opened',
                                                  referenceId: int.tryParse(book.id),
                                                  referenceName: book.title,
                                                );
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) => BookPdfViewerScreen(book: book),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(Icons.menu_book, size: 14, color: Colors.white),
                                              label: const Text("Open", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.primary,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                                minimumSize: const Size(80, 32),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
