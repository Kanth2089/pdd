import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/html_file_picker.dart';

class AdminAddBookSimpleScreen extends StatefulWidget {
  const AdminAddBookSimpleScreen({super.key});

  @override
  State<AdminAddBookSimpleScreen> createState() => _AdminAddBookSimpleScreenState();
}

class _AdminAddBookSimpleScreenState extends State<AdminAddBookSimpleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController(); // Assuming books.php supports it or ignores it. We send what we have.
  final _urlController = TextEditingController();
  
  String _selectedCategory = 'Police';
  final List<String> _categories = ['Police', 'Banking', 'Railway', 'SSC', 'Groups', 'TSPSC', 'APPSC', 'UPSC', 'Other'];
  
  String? _pickedPdfPath;
  Uint8List? _pickedPdfBytes;
  String? _pickedPdfName;
  bool _isSaving = false;

  Future<void> _pickFile() async {
    try {
      if (kIsWeb) {
        final file = await WebFilePickerHelper.pickFile(accept: '.pdf');
        if (file == null) return;
        setState(() {
          _pickedPdfPath = null;
          _pickedPdfBytes = file.bytes;
          _pickedPdfName = file.name;
        });
      } else {
        final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        if (result.isNotEmpty) {
          final file = result.first; // file is a dart:io File in this file_picker version
          final bytes = await file.readAsBytes();
          setState(() {
            _pickedPdfPath = file.path;
            _pickedPdfBytes = bytes;
            _pickedPdfName = file.name;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/books.php');
      var request = http.MultipartRequest('POST', uri);
      
      request.fields['book_name'] = _titleController.text.trim();
      request.fields['category'] = _selectedCategory;
      request.fields['author'] = _authorController.text.trim();
      
      if (_pickedPdfBytes != null || _pickedPdfPath != null) {
        if (kIsWeb && _pickedPdfBytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'pdf_file',
            _pickedPdfBytes!,
            filename: _pickedPdfName ?? 'book.pdf',
            contentType: MediaType('application', 'pdf'),
          ));
        } else if (_pickedPdfPath != null) {
          request.files.add(await http.MultipartFile.fromPath(
            'pdf_file',
            _pickedPdfPath!,
            contentType: MediaType('application', 'pdf'),
          ));
        }
      } else {
        request.fields['book_link'] = _urlController.text.trim();
      }
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Book added successfully!'), backgroundColor: AppColors.success),
            );
            Navigator.of(context).pop(true); // Return true to signal refresh
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data['message'] ?? 'Failed to add book'), backgroundColor: AppColors.error),
            );
          }
        }
      } else {
         if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Server Error: ${response.statusCode}'), backgroundColor: AppColors.error),
            );
          }
      }
    } catch(e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Book (Simple)', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Book Title',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _authorController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Author (Optional)',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  dropdownColor: AppColors.cardBg,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(color: AppColors.textPrimary)))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 16),
                
                const Text('PDF File (Required)', style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickFile,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.picture_as_pdf, color: AppColors.error),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _pickedPdfName != null ? _pickedPdfName! : 'Tap to select PDF file...',
                            style: TextStyle(color: _pickedPdfName != null ? AppColors.textPrimary : AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_pickedPdfName != null)
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => setState(() {
                              _pickedPdfName = null;
                              _pickedPdfBytes = null;
                              _pickedPdfPath = null;
                            }),
                          )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(child: Text('OR', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold))),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _urlController,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'PDF URL or Link',
                    labelStyle: const TextStyle(color: AppColors.textSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (val) {
                    if (_pickedPdfName == null && (val == null || val.trim().isEmpty)) {
                      return 'Please select a PDF file or provide a URL';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _isSaving ? null : _saveBook,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSaving 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Book', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
