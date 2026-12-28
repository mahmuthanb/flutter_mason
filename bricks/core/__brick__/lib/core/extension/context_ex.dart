import 'package:material_ui/material_ui.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:{{name.snakeCase()}}/core/util/loading_dialog.dart';

extension BuildContextEx on BuildContext {
  Future<List<XFile>> pickImage(ImageSource source,
      {int? selectableItemCount, bool isSupportAlfa = false}) async {
    final imagePicker = ImagePicker();
    final List<XFile> images;

    if (selectableItemCount != null && selectableItemCount > 1) {
      // Not every platform enforces the limit.
      images = (await imagePicker.pickMultiImage(limit: selectableItemCount))
          .take(selectableItemCount)
          .toList();
    } else {
      final image = await imagePicker.pickImage(source: source);
      images = [?image];
    }
    if (images.isEmpty) return [];

    final loading = mounted ? LoadingDialog.show(this) : null;
    try {
      final compressed = await Future.wait(images.map(
          (image) => _compressImage(image, isSupportAlfa: isSupportAlfa)));
      return compressed.whereType<XFile>().toList();
    } finally {
      loading?.close();
    }
  }
}

Future<XFile?> _compressImage(XFile file, {bool isSupportAlfa = false}) async {
  final filePath = file.path;
  final splitted = filePath.substring(0, filePath.lastIndexOf('.'));
  if (isSupportAlfa) {
    final outPath = "${splitted}_out.png";
    final compressedImage = await FlutterImageCompress.compressAndGetFile(
        file.path, outPath,
        minWidth: 1000,
        minHeight: 1000,
        quality: 50,
        format: CompressFormat.png);
    return compressedImage;
  } else {
    final outPath = "${splitted}_out.jpeg";
    final compressedImage = await FlutterImageCompress.compressAndGetFile(
      filePath,
      outPath,
      minWidth: 1000,
      minHeight: 1000,
      quality: 50,
    );
    return compressedImage;
  }
}

extension ThemeEx on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
}
