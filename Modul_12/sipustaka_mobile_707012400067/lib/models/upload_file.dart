import 'dart:typed_data';

class UploadFile {
  final String name;
  final Uint8List bytes;
  const UploadFile(this.name, this.bytes);
  String get extension => name.split('.').last.toLowerCase();
  String? get validationError {
    if (!['jpg', 'jpeg', 'png'].contains(extension)) {
      return 'Sampul harus berformat jpg, jpeg, atau png';
    }
    if (bytes.length > 2 * 1024 * 1024) return 'Ukuran sampul maksimal 2 MB';
    return null;
  }
}
