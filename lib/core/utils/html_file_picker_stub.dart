import 'dart:typed_data';

class WebFilePickerHelper {
  static Future<WebPickedFile?> pickFile({required String accept}) async {
    // Return null fallback for non-web platforms (they will use FilePicker package)
    return null;
  }
}

class WebPickedFile {
  final String name;
  final Uint8List bytes;
  final int size;
  WebPickedFile({required this.name, required this.bytes, required this.size});
}
