import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class SelectedDocument {
  const SelectedDocument({required this.name, required this.bytes});
  final String name;
  final Uint8List bytes;
}

class DocumentSelectionService {
  const DocumentSelectionService();

  Future<String?> selectDocumentName() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: false,
    );
    return result?.files.singleOrNull?.name;
  }

  Future<SelectedDocument?> selectDocumentData() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    final file = result?.files.singleOrNull;
    if (file == null) return null;
    if (file.bytes == null || file.bytes!.isEmpty) {
      throw StateError('The selected file could not be read.');
    }
    return SelectedDocument(name: file.name, bytes: file.bytes!);
  }
}
