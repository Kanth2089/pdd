// ignore_for_file: deprecated_member_use
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

class WebFilePickerHelper {
  static Future<WebPickedFile?> pickFile({required String accept}) async {
    final uploadInput = html.FileUploadInputElement();
    uploadInput.accept = accept;
    
    // Append it to body and click it to ensure compatibility
    html.document.body?.append(uploadInput);
    uploadInput.click();

    // Wait for the user to select the file
    await uploadInput.onChange.first;
    
    if (uploadInput.files == null || uploadInput.files!.isEmpty) {
      uploadInput.remove();
      return null;
    }

    final file = uploadInput.files!.first;
    final reader = html.FileReader();
    
    reader.readAsArrayBuffer(file);
    await reader.onLoadEnd.first;

    final result = reader.result;
    Uint8List bytes;
    
    if (result is Uint8List) {
      bytes = result;
    } else if (result is ByteBuffer) {
      bytes = Uint8List.view(result);
    } else {
      throw Exception("Unexpected FileReader result type: ${result?.runtimeType}");
    }
    
    uploadInput.remove();
    return WebPickedFile(
      name: file.name,
      bytes: bytes,
      size: file.size,
    );
  }
}

class WebPickedFile {
  final String name;
  final Uint8List bytes;
  final int size;
  WebPickedFile({required this.name, required this.bytes, required this.size});
}
