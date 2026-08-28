import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../books/domain/book_model.dart';
import '../../../books/presentation/providers/books_provider.dart';
import '../../../../core/utils/html_file_picker.dart';

class AdminAddBookScreen extends StatefulWidget {
  final BookModel? bookToEdit;
  const AdminAddBookScreen({super.key, this.bookToEdit});

  @override
  State<AdminAddBookScreen> createState() => _AdminAddBookScreenState();
}

class _AdminAddBookScreenState extends State<AdminAddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'Police';
  String _selectedExamType = 'Other';

  // Temporary paths and bytes for picked files
  String? _pickedCoverPath;
  Uint8List? _pickedCoverBytes;
  String? _pickedCoverName;

  String? _pickedPdfPath;
  Uint8List? _pickedPdfBytes;
  String? _pickedPdfName;
  int _pickedPdfSize = 0;

  // Existing/Saved paths
  String? _existingCoverUrl;
  String? _existingPdfUrl;

  bool _isSaving = false;
  String _appDocDirPath = '';

  final List<String> _categories = ['Police', 'UPSC', 'Groups', 'Banking', 'Railway', 'SSC', 'Other Competitive Exams'];
  final List<String> _examTypes = [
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
    if (widget.bookToEdit != null) {
      _titleController.text = widget.bookToEdit!.title;
      _authorController.text = widget.bookToEdit!.author;
      _subjectController.text = widget.bookToEdit!.subject;
      _descriptionController.text = widget.bookToEdit!.description;
      _selectedCategory = widget.bookToEdit!.category;
      _selectedExamType = widget.bookToEdit!.examType;
      _existingCoverUrl = widget.bookToEdit!.coverUrl;
      _existingPdfUrl = widget.bookToEdit!.pdfUrl;
    }
  }

  Future<void> _getAppDocDir() async {
    final dir = await getApplicationDocumentsDirectory();
    setState(() {
      _appDocDirPath = dir.path;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save(BooksProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    if (_pickedPdfPath == null && _pickedPdfBytes == null && _existingPdfUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a PDF file."), backgroundColor: AppColors.error),
      );
      return;
    }

    if (_pickedCoverPath == null && _pickedCoverBytes == null && _existingCoverUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a book cover image."), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      String finalCoverUrl = _existingCoverUrl ?? '';
      String finalPdfUrl = _existingPdfUrl ?? '';

      // Save Cover Image if newly picked
      if (_pickedCoverPath != null || _pickedCoverBytes != null) {
        // Delete old cover image if it was local to free space
        if (_existingCoverUrl != null && _existingCoverUrl!.startsWith('uploads/')) {
          final oldCover = File(p.join(_appDocDirPath, _existingCoverUrl!));
          if (await oldCover.exists()) {
            try {
              await oldCover.delete();
            } catch (_) {}
          }
        }
        
        finalCoverUrl = await provider.saveFile(
          sourcePath: _pickedCoverPath,
          sourceBytes: _pickedCoverBytes,
          fileName: _pickedCoverName ?? 'cover.jpg',
          folderName: 'images',
        );
      }

      // Save PDF if newly picked
      if (_pickedPdfPath != null || _pickedPdfBytes != null) {
        // Delete old PDF if it was local
        if (_existingPdfUrl != null && _existingPdfUrl!.startsWith('uploads/')) {
          final oldPdf = File(p.join(_appDocDirPath, _existingPdfUrl!));
          if (await oldPdf.exists()) {
            try {
              await oldPdf.delete();
            } catch (_) {}
          }
        }
        
        finalPdfUrl = await provider.saveFile(
          sourcePath: _pickedPdfPath,
          sourceBytes: _pickedPdfBytes,
          fileName: _pickedPdfName ?? 'book.pdf',
          folderName: 'books',
        );
      }

      // Calculate file size
      String finalSize = widget.bookToEdit?.fileSize ?? 'Unknown size';
      if (_pickedPdfSize > 0) {
        finalSize = '${(_pickedPdfSize / (1024 * 1024)).toStringAsFixed(1)} MB';
      }

      final book = BookModel(
        id: widget.bookToEdit?.id ?? 'b_${const Uuid().v4()}',
        title: _titleController.text.trim(),
        author: _authorController.text.trim(),
        subject: _subjectController.text.trim(),
        category: _selectedCategory,
        examType: _selectedExamType,
        description: _descriptionController.text.trim(),
        coverUrl: finalCoverUrl,
        pdfUrl: finalPdfUrl,
        fileSize: finalSize,
        uploadedAt: widget.bookToEdit?.uploadedAt ?? DateTime.now().toIso8601String(),
        chapters: widget.bookToEdit?.chapters ?? [],
        isFavorite: widget.bookToEdit?.isFavorite ?? false,
        isDownloaded: true,
      );

      await provider.saveBook(book);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.bookToEdit != null ? "Book updated successfully!" : "Book added successfully!"),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving book: $e"), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildCoverPreview() {
    if (_pickedCoverBytes != null) {
      return Image.memory(
        _pickedCoverBytes!,
        fit: BoxFit.cover,
      );
    } else if (_pickedCoverPath != null) {
      return Image.file(
        File(_pickedCoverPath!),
        fit: BoxFit.cover,
      );
    } else if (_existingCoverUrl != null) {
      if (_existingCoverUrl!.startsWith('http')) {
        return Image.network(
          _existingCoverUrl!,
          fit: BoxFit.cover,
        );
      } else if (_existingCoverUrl!.isNotEmpty && _appDocDirPath.isNotEmpty) {
        return Image.file(
          File(p.join(_appDocDirPath, _existingCoverUrl!)),
          fit: BoxFit.cover,
        );
      }
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.image, size: 40, color: AppColors.textSecondary),
        SizedBox(height: 8),
        Text("No cover image selected", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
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

    final booksProvider = Provider.of<BooksProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.bookToEdit != null ? "Edit Book" : "Add Book",
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 16),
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
        child: _isSaving
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 16),
                    Text("Saving book & copying files...", style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Book Cover Picker
                      GestureDetector(
                        onTap: () async {
                          try {
                            if (kIsWeb) {
                              final file = await WebFilePickerHelper.pickFile(accept: '.jpg,.jpeg,.png');
                              if (file == null) return;
                              setState(() {
                                _pickedCoverPath = null;
                                _pickedCoverBytes = file.bytes;
                                _pickedCoverName = file.name;
                              });
                            } else {
                              final result = await FilePicker.pickFiles(
                                type: FileType.any,
                              );
                              if (result.isNotEmpty) {
                                final file = result.first;
                                final ext = p.extension(file.name).toLowerCase();
                                if (ext != '.jpg' && ext != '.jpeg' && ext != '.png') {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Only JPG, JPEG, and PNG images are allowed for the cover!"),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                  return;
                                }
                                final bytes = await file.readAsBytes();
                                setState(() {
                                  _pickedCoverPath = file.path;
                                  _pickedCoverBytes = bytes;
                                  _pickedCoverName = file.name;
                                });
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Error picking cover: $e"), backgroundColor: AppColors.error),
                              );
                            }
                          }
                        },
                        child: Center(
                          child: Container(
                            width: 140,
                            height: 180,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _buildCoverPreview(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                        onPressed: () async {
                          try {
                            if (kIsWeb) {
                              final file = await WebFilePickerHelper.pickFile(accept: '.jpg,.jpeg,.png');
                              if (file == null) return;
                              setState(() {
                                _pickedCoverPath = null;
                                _pickedCoverBytes = file.bytes;
                                _pickedCoverName = file.name;
                              });
                            } else {
                              final result = await FilePicker.pickFiles(
                                type: FileType.any,
                              );
                              if (result.isNotEmpty) {
                                final file = result.first;
                                final ext = p.extension(file.name).toLowerCase();
                                if (ext != '.jpg' && ext != '.jpeg' && ext != '.png') {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Only JPG, JPEG, and PNG images are allowed for the cover!"),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                  return;
                                }
                                final bytes = await file.readAsBytes();
                                setState(() {
                                  _pickedCoverPath = file.path;
                                  _pickedCoverBytes = bytes;
                                  _pickedCoverName = file.name;
                                });
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Error picking cover: $e"), backgroundColor: AppColors.error),
                              );
                            }
                          }
                        },
                          icon: const Icon(Icons.photo_library_outlined, size: 18, color: AppColors.primary),
                          label: const Text("Select Cover Image", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Book Name
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: "Book Name",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? "Book name is required" : null,
                      ),
                      const SizedBox(height: 16),

                      // Author Name
                      TextFormField(
                        controller: _authorController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: "Author Name",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? "Author name is required" : null,
                      ),
                      const SizedBox(height: 16),

                      // Subject
                      TextFormField(
                        controller: _subjectController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: "Subject",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? "Subject is required" : null,
                      ),
                      const SizedBox(height: 16),

                      // Category Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        dropdownColor: AppColors.cardBg,
                        decoration: InputDecoration(
                          labelText: "Category",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(value: cat, child: Text(cat, style: const TextStyle(color: AppColors.textPrimary)));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedCategory = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Exam Type Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedExamType,
                        dropdownColor: AppColors.cardBg,
                        decoration: InputDecoration(
                          labelText: "Exam Type",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        items: _examTypes.map((exam) {
                          return DropdownMenuItem(value: exam, child: Text(exam, style: const TextStyle(color: AppColors.textPrimary)));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedExamType = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: "Description",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                        ),
                        maxLines: 4,
                        validator: (val) => val == null || val.trim().isEmpty ? "Description is required" : null,
                      ),
                      const SizedBox(height: 24),

                      // PDF File Picker
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.picture_as_pdf, color: AppColors.error),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "PDF File",
                                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _pickedPdfName != null
                                            ? _pickedPdfName!
                                            : _pickedPdfPath != null
                                                ? p.basename(_pickedPdfPath!)
                                                : _existingPdfUrl != null
                                                    ? p.basename(_existingPdfUrl!)
                                                    : "No PDF file selected",
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  if (kIsWeb) {
                                    final file = await WebFilePickerHelper.pickFile(accept: '.pdf');
                                    if (file == null) return;
                                    
                                    final fileSizeMB = file.size / (1024 * 1024);
                                    if (fileSizeMB > 50) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("File size exceeds 50MB limit!"), backgroundColor: AppColors.error),
                                        );
                                      }
                                      return;
                                    }
                                    
                                    setState(() {
                                      _pickedPdfPath = null;
                                      _pickedPdfBytes = file.bytes;
                                      _pickedPdfName = file.name;
                                      _pickedPdfSize = file.size;
                                    });
                                  } else {
                                    final result = await FilePicker.pickFiles(
                                      type: FileType.any,
                                    );
                                    if (result.isNotEmpty) {
                                      final file = result.first;
                                      if (!file.name.toLowerCase().endsWith('.pdf')) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text("Only PDF files are allowed!"), backgroundColor: AppColors.error),
                                            );
                                          }
                                          return;
                                      }
                                      
                                      final fileSize = await file.length();
                                      final fileSizeMB = fileSize / (1024 * 1024);
                                      if (fileSizeMB > 50) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text("File size exceeds 50MB limit!"), backgroundColor: AppColors.error),
                                            );
                                          }
                                          return;
                                      }

                                      final bytes = await file.readAsBytes();
                                      setState(() {
                                        _pickedPdfPath = file.path;
                                        _pickedPdfBytes = bytes;
                                        _pickedPdfName = file.name;
                                        _pickedPdfSize = fileSize;
                                      });
                                    }
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Error picking PDF: $e"), backgroundColor: AppColors.error),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.folder_open_outlined, color: AppColors.primary, size: 18),
                              label: const Text("Select PDF File", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Save/Update Button
                      ElevatedButton(
                        onPressed: () => _save(booksProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          widget.bookToEdit != null ? "Save Changes" : "Save Book",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
