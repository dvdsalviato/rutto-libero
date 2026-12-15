import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'plate_dialog.dart';
import 'store.dart';
import 'theme.dart';

/// La foto di una coppia trovata, a schermo intero.
class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key, required this.store, required this.pair});
  final AlbumStore store;
  final String pair;

  @override
  State<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<PhotoPage> {
  late String pair = widget.pair;

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _editPlate(PlateEntry e) async {
    final text = await showPlateDialog(
      context,
      store: widget.store,
      initial: e.plate,
      ignorePair: pair,
      title: 'Correggi la targa',
      confirmLabel: 'Salva',
    );
    if (text == null) return;
    await widget.store.rename(pair, text);
    setState(() => pair = pairOf(text));
  }

  Future<void> _changePhoto() async {
    final f = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 88, maxWidth: 2400);
    if (f == null) return;
    await widget.store.replacePhoto(pair, f.path);
    setState(() {});
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Togliere $pair dall\'album?'),
        content: const Text('La foto verrà cancellata.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annulla')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Togli')),
        ],
      ),
    );
    if (ok != true) return;
    await widget.store.remove(pair);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.store.entryFor(pair);
    if (e == null) {
      return const Scaffold(body: Center(child: Text('Foto non trovata')));
    }
    return Scaffold(
      backgroundColor: AppColors.dark,
      appBar: AppBar(
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.yellow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(pair,
              style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
        ),
        actions: [
          IconButton(
            tooltip: 'Togli dall\'album',
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: InteractiveViewer(
                    maxScale: 6,
                    child: Image.file(File(e.photoPath), fit: BoxFit.contain),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Targa · tocca per correggere',
                  style: TextStyle(
                      color: Color(0xFFB9B5AA),
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Material(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _editPlate(e),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(children: [
                      Expanded(
                        child: Text(e.plate,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5)),
                      ),
                      const Icon(Icons.edit_outlined, color: Color(0xFFB9B5AA)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text('Aggiunta il ${_date(e.addedAt)}',
                  style: const TextStyle(color: Color(0xFFB9B5AA))),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _changePhoto,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.muted),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Cambia foto'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () => Share.shareXFiles([XFile(e.photoPath)],
                          text: 'Trovata la $pair! ${e.plate}'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.paper,
                        foregroundColor: AppColors.ink,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Condividi'),
                    ),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
