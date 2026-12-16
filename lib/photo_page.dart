import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'capture.dart';
import 'models.dart';
import 'plate_dialog.dart';
import 'store.dart';
import 'theme.dart';

/// Le foto di una coppia trovata, a schermo intero.
/// Si scorre col dito se ce n'è più di una.
class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key, required this.store, required this.pair});
  final AlbumStore store;
  final String pair;

  @override
  State<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<PhotoPage> {
  late String pair = widget.pair;
  int index = 0;
  final PageController _pages = PageController();

  AlbumStore get store => widget.store;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _jumpTo(int i) {
    setState(() => index = i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pages.hasClients) _pages.jumpToPage(i);
    });
  }

  Future<void> _editPlate(PlateEntry e) async {
    final text = await showPlateDialog(
      context,
      store: store,
      initial: e.plate,
      ignorePair: pair,
      title: 'Correggi la targa',
      confirmLabel: 'Salva',
    );
    if (text == null) return;
    await store.rename(e, text);
    final newPair = e.pair;
    pair = newPair;
    _jumpTo(store.photosFor(newPair).indexOf(e).clamp(0, 999));
  }

  Future<void> _changePhoto(PlateEntry e) async {
    final f = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 92);
    if (f == null) return;
    await store.replacePhoto(e, f.path);
    setState(() {});
  }

  Future<void> _addAnother() async {
    final before = store.photosFor(pair).length;
    await askSourceAndAdd(context, store, hintPair: pair);
    if (!mounted) return;
    final list = store.photosFor(pair);
    if (list.length > before) _jumpTo(list.length - 1);
  }

  Future<void> _setCover(PlateEntry e) async {
    await store.setCover(e);
    if (!mounted) return;
    _jumpTo(0);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ora è la copertina nell\'album')),
    );
  }

  Future<void> _delete(PlateEntry e, int count) async {
    final last = count == 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(last
            ? 'Togliere $pair dall\'album?'
            : 'Cancellare questa foto?'),
        content: Text(last
            ? 'È l\'unica foto di $pair: la casella tornerà vuota.'
            : 'Le altre foto di $pair restano.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annulla')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cancella')),
        ],
      ),
    );
    if (ok != true) return;
    await store.remove(e);
    if (!mounted) return;
    if (last) {
      Navigator.pop(context);
    } else {
      _jumpTo((index - 1).clamp(0, 999));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final photos = store.photosFor(pair);
        if (photos.isEmpty) {
          return const Scaffold(
              body: Center(child: Text('Foto non trovata')));
        }
        final i = index.clamp(0, photos.length - 1);
        final e = photos[i];
        final isCover = i == 0;
        return Scaffold(
          backgroundColor: AppColors.dark,
          appBar: AppBar(
            backgroundColor: AppColors.dark,
            foregroundColor: Colors.white,
            title: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              if (photos.length > 1) ...[
                const SizedBox(width: 10),
                Text('${i + 1} di ${photos.length}',
                    style: const TextStyle(
                        color: Color(0xFFB9B5AA), fontSize: 15)),
              ],
            ]),
            actions: [
              if (photos.length > 1)
                IconButton(
                  tooltip: isCover ? 'È la copertina' : 'Usa come copertina',
                  icon: Icon(isCover ? Icons.star : Icons.star_border,
                      color: isCover ? AppColors.yellow : Colors.white),
                  onPressed: isCover ? null : () => _setCover(e),
                ),
              IconButton(
                tooltip: 'Cancella questa foto',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(e, photos.length),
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
                      child: PageView.builder(
                        controller: _pages,
                        itemCount: photos.length,
                        onPageChanged: (p) => setState(() => index = p),
                        itemBuilder: (_, p) => InteractiveViewer(
                          maxScale: 6,
                          child: Image.file(File(photos[p].photoPath),
                              fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                  if (photos.length > 1) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var d = 0; d < photos.length; d++)
                          Container(
                            width: d == i ? 18 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: d == i
                                  ? AppColors.yellow
                                  : const Color(0xFF4A4D55),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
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
                          const Icon(Icons.edit_outlined,
                              color: Color(0xFFB9B5AA)),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Aggiunta il ${_date(e.addedAt)}',
                      style: const TextStyle(color: Color(0xFFB9B5AA))),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _addAnother,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: const Text('Aggiungi foto'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.muted),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 52,
                      width: 52,
                      child: OutlinedButton(
                        onPressed: () => _changePhoto(e),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.muted),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Icon(Icons.swap_horiz,
                            semanticLabel: 'Sostituisci questa foto'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 52,
                      width: 52,
                      child: FilledButton(
                        onPressed: () => Share.shareXFiles(
                            [XFile(e.photoPath)],
                            text: 'Trovata la $pair! ${e.plate}'),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: AppColors.paper,
                          foregroundColor: AppColors.ink,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Icon(Icons.share_outlined,
                            semanticLabel: 'Condividi'),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
