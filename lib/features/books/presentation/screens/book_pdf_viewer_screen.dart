import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/constants/api_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/book_model.dart';

class BookPdfViewerScreen extends StatefulWidget {
  final BookModel book;

  const BookPdfViewerScreen({super.key, required this.book});

  @override
  State<BookPdfViewerScreen> createState() => _BookPdfViewerScreenState();
}

class _BookPdfViewerScreenState extends State<BookPdfViewerScreen> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  bool _isLoading = true;
  String? _resolvedPath;
  Uint8List? _pdfBytes;
  bool _isFileNotExist = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _resolvePdfPath();
    _logBookOpen();
  }

  Future<void> _logBookOpen() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.currentUser;
      if (user != null) {
        final dio = Dio();
        await dio.post(
          '${ApiConfig.baseUrl}/user_records.php',
          data: {
            'user_id': int.parse(user.uid),
            'event_type': 'book_open',
            'detail': widget.book.title,
          },
        );
      }
    } catch (e) {
      debugPrint("Error logging book open: $e");
    }
  }

  Future<void> _resolvePdfPath() async {
    String pdfUrl = widget.book.pdfUrl.trim();

    // Normalize backslashes to forward slashes
    pdfUrl = pdfUrl.replaceAll('\\', '/');

    // If it contains a reference to the htdocs/studyapp server folder, extract the relative path
    if (pdfUrl.contains('htdocs/studyapp/')) {
      final parts = pdfUrl.split('htdocs/studyapp/');
      if (parts.length > 1) {
        pdfUrl = parts[1];
      }
    } else if (pdfUrl.contains('htdocs/')) {
      final parts = pdfUrl.split('htdocs/');
      if (parts.length > 1) {
        pdfUrl = parts[1];
      }
    }

    // Remove leading slash if any
    if (pdfUrl.startsWith('/')) {
      pdfUrl = pdfUrl.substring(1);
    }

    if (pdfUrl.isNotEmpty && 
        !pdfUrl.startsWith('http://') && 
        !pdfUrl.startsWith('https://') && 
        !pdfUrl.startsWith('data:') && 
        !pdfUrl.contains(':/')) {
      final serverBase = ApiConfig.baseUrl.replaceAll('/api', '');
      pdfUrl = '$serverBase/$pdfUrl';
    }

    if (pdfUrl.isEmpty) {
      setState(() {
        _isLoading = false;
        _isFileNotExist = true;
        _errorMsg = "No PDF file path is stored in the database.";
      });
      return;
    }

    if (pdfUrl.startsWith('data:application/pdf;base64,')) {
      try {
        final base64Content = pdfUrl.split(',').last;
        final decodedBytes = base64Decode(base64Content);
        setState(() {
          _pdfBytes = decodedBytes;
          _resolvedPath = 'memory';
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
          _isFileNotExist = true;
          _errorMsg = "Failed to decode base64 PDF data: $e";
        });
      }
    } else if (pdfUrl.startsWith('http://') || pdfUrl.startsWith('https://')) {
      setState(() {
        _resolvedPath = pdfUrl;
        _isLoading = false;
      });
    } else {
      try {
        final appDir = await getApplicationDocumentsDirectory();
        final absolutePath = p.join(appDir.path, pdfUrl);
        final file = File(absolutePath);
        
        if (await file.exists()) {
          setState(() {
            _resolvedPath = absolutePath;
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
            _isFileNotExist = true;
            _errorMsg = "Local file not found at path: $pdfUrl.\nIt may have been deleted or moved.";
          });
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
          _isFileNotExist = true;
          _errorMsg = "Error loading local file: $e";
        });
      }
    }
  }

  Future<void> _openInBrowser() async {
    String urlToOpen = _resolvedPath ?? widget.book.pdfUrl;
    
    if (urlToOpen.isNotEmpty && 
        !urlToOpen.startsWith('http://') && 
        !urlToOpen.startsWith('https://') && 
        !urlToOpen.startsWith('data:') && 
        !urlToOpen.startsWith('/') && 
        !urlToOpen.contains(':\\') && 
        !urlToOpen.contains(':/')) {
      final serverBase = ApiConfig.baseUrl.replaceAll('/api', '');
      urlToOpen = '$serverBase/$urlToOpen';
    }

    if (urlToOpen.startsWith('data:application/pdf;base64,')) {
      _showSnackBar("Cannot open embedded database PDF in browser. Please use in-app viewer.");
      return;
    }
    
    if (urlToOpen.startsWith('http://') || urlToOpen.startsWith('https://')) {
      final uri = Uri.parse(urlToOpen);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showSnackBar("Could not open PDF in browser.");
      }
    } else if (urlToOpen.isNotEmpty) {
      try {
        final fileUri = Uri.file(urlToOpen);
        if (await canLaunchUrl(fileUri)) {
          await launchUrl(fileUri, mode: LaunchMode.externalApplication);
        } else {
          _showSnackBar("Could not open local PDF in external app.");
        }
      } catch (e) {
        _showSnackBar("Error opening local PDF: $e");
      }
    } else {
      _showSnackBar("No valid path to open.");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyWidget;

    if (_isLoading) {
      bodyWidget = const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text("Loading PDF Viewer...", style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    } else if (_isFileNotExist || _resolvedPath == null) {
      bodyWidget = Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              const Text(
                "PDF Loading Error",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMsg ?? "An error occurred while loading the PDF file.",
                style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _openInBrowser,
                icon: const Icon(Icons.open_in_browser, color: Colors.white),
                label: const Text("Open externally"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      bodyWidget = Stack(
        children: [
          _pdfBytes != null
              ? SfPdfViewer.memory(
                  _pdfBytes!,
                  key: _pdfViewerKey,
                  canShowScrollHead: false,
                  canShowScrollStatus: true,
                  onDocumentLoaded: (details) {
                    setState(() {
                      _isLoading = false;
                    });
                  },
                  onDocumentLoadFailed: (details) {
                    setState(() {
                      _errorMsg = details.description;
                      _pdfBytes = null;
                      _resolvedPath = null;
                    });
                  },
                )
              : _resolvedPath!.startsWith('http://') || _resolvedPath!.startsWith('https://')
                  ? SfPdfViewer.network(
                      _resolvedPath!,
                      key: _pdfViewerKey,
                      canShowScrollHead: false,
                      canShowScrollStatus: true,
                      onDocumentLoaded: (details) {
                        setState(() {
                          _isLoading = false;
                        });
                      },
                      onDocumentLoadFailed: (details) {
                        setState(() {
                          _errorMsg = details.description;
                          _resolvedPath = null;
                        });
                      },
                    )
                  : SfPdfViewer.file(
                      File(_resolvedPath!),
                      key: _pdfViewerKey,
                      canShowScrollHead: false,
                      canShowScrollStatus: true,
                      onDocumentLoaded: (details) {
                        setState(() {
                          _isLoading = false;
                        });
                      },
                      onDocumentLoadFailed: (details) {
                        setState(() {
                          _errorMsg = details.description;
                          _resolvedPath = null;
                        });
                      },
                    ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.book.title,
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: SafeArea(child: bodyWidget),
    );
  }
}
