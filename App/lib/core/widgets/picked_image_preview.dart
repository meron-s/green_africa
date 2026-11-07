import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Preview for [XFile] picks — works on mobile and Flutter Web (no [Image.file]).
class PickedImagePreview extends StatefulWidget {
  final XFile file;
  final BoxFit fit;

  const PickedImagePreview({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
  });

  @override
  State<PickedImagePreview> createState() => _PickedImagePreviewState();
}

class _PickedImagePreviewState extends State<PickedImagePreview> {
  Uint8List? _bytes;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.file.readAsBytes();
      if (mounted) setState(() => _bytes = data);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes != null) {
      return Image.memory(_bytes!, fit: widget.fit);
    }
    if (_error != null) {
      return ColoredBox(
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.grey),
        ),
      );
    }
    return const ColoredBox(
      color: Color(0xFFF1F5F9),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
