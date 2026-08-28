class ChapterModel {
  final String title;
  final String content;
  final List<String> topics;

  ChapterModel({
    required this.title,
    required this.content,
    required this.topics,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'topics': topics,
    };
  }

  factory ChapterModel.fromMap(Map<String, dynamic> map) {
    return ChapterModel(
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      topics: List<String>.from(map['topics'] ?? []),
    );
  }
}

class BookModel {
  final String id;
  final String title;
  final String author;
  final String category; // School, College, Competitive Exams (Police, Banking, SSC, TSPSC, etc.)
  final String examType; // Police Constable, Police SI, Groups, Banking, Railway, SSC, UPSC, Other
  final String subject;
  final String description;
  final String coverUrl;
  final String pdfUrl;
  final String fileSize;
  final bool isFavorite;
  final bool isDownloaded;
  final String? localPath;
  final List<ChapterModel> chapters;
  final String uploadedAt;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.subject,
    required this.description,
    required this.coverUrl,
    required this.pdfUrl,
    required this.fileSize,
    this.examType = 'Other',
    this.isFavorite = false,
    this.isDownloaded = false,
    this.localPath,
    this.chapters = const [],
    this.uploadedAt = '',
  });

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? category,
    String? examType,
    String? subject,
    String? description,
    String? coverUrl,
    String? pdfUrl,
    String? fileSize,
    bool? isFavorite,
    bool? isDownloaded,
    String? localPath,
    List<ChapterModel>? chapters,
    String? uploadedAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      examType: examType ?? this.examType,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      fileSize: fileSize ?? this.fileSize,
      isFavorite: isFavorite ?? this.isFavorite,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      localPath: localPath ?? this.localPath,
      chapters: chapters ?? this.chapters,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'examType': examType,
      'subject': subject,
      'description': description,
      'coverUrl': coverUrl,
      'pdfUrl': pdfUrl,
      'fileSize': fileSize,
      'isFavorite': isFavorite,
      'isDownloaded': isDownloaded,
      'localPath': localPath,
      'chapters': chapters.map((c) => c.toMap()).toList(),
      'uploadedAt': uploadedAt,
    };
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] ?? '',
      title: map['title'] ?? map['book_name'] ?? '',
      author: map['author'] ?? '',
      category: map['category'] ?? '',
      examType: map['examType'] ?? map['exam_type'] ?? 'Other',
      subject: map['subject'] ?? '',
      description: map['description'] ?? '',
      coverUrl: map['coverUrl'] ?? map['cover_image'] ?? '',
      pdfUrl: map['pdfUrl'] ?? map['pdf_file'] ?? '',
      fileSize: map['fileSize'] ?? '',
      isFavorite: map['isFavorite'] ?? false,
      isDownloaded: map['isDownloaded'] ?? false,
      localPath: map['localPath'],
      chapters: List<ChapterModel>.from(
        (map['chapters'] as List?)?.map((c) => ChapterModel.fromMap(c as Map<String, dynamic>)) ?? [],
      ),
      uploadedAt: map['uploadedAt'] ?? map['uploaded_at'] ?? '',
    );
  }
}
