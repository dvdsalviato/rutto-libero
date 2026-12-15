import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'models.dart';
import 'ocr.dart';
import 'plate_dialog.dart';
import 'store.dart';

final _picker = ImagePicker();

/// Scatta (con la fotocamera del telefono, zoom compreso) o sceglie
/// dalla galleria, legge la targa e la fa confermare/correggere.
Future<void> captureAndAdd(
  BuildContext context,
  AlbumStore store,
  ImageSource source, {
  String? hintPair,
}) async {
  final XFile? file = await _picker.pickImage(
    source: source,
    imageQuality: 88,
    maxWidth: 2400,
  );
  if (file == null || !context.mounted) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  final read = await readPlate(file.path);
  if (!context.mounted) return;
  Navigator.of(context).pop();

  final plate = await showPlateDialog(
    context,
    store: store,
    initial: read ?? (hintPair ?? ''),
    title: read != null ? 'Targa letta' : 'Non sono riuscito a leggerla',
  );
  if (plate == null || !context.mounted) return;

  await store.add(plate, file.path);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${pairOf(plate)} aggiunta all\'album')),
  );
}

/// Chiede se usare fotocamera o galleria.
Future<void> askSourceAndAdd(
  BuildContext context,
  AlbumStore store, {
  String? hintPair,
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (hintPair != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Cerchi una $hintPair?',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: const Text('Scatta una foto'),
          onTap: () => Navigator.pop(ctx, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Carica dalla galleria'),
          onTap: () => Navigator.pop(ctx, ImageSource.gallery),
        ),
        const SizedBox(height: 8),
      ]),
    ),
  );
  if (source == null || !context.mounted) return;
  await captureAndAdd(context, store, source, hintPair: hintPair);
}
