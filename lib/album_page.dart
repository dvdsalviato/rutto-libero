import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'capture.dart';
import 'models.dart';
import 'photo_page.dart';
import 'store.dart';
import 'theme.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({super.key, required this.store});
  final AlbumStore store;

  @override
  State<AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<AlbumPage> {
  String? _current;

  AlbumStore get store => widget.store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.loaded) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final current = _current ?? store.newestLetter;
        final pct = (store.total / kTotalPairs * 1000).round() / 10;
        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('LA MIA COLLEZIONE',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                              color: AppColors.muted)),
                      Text('Album targhe',
                          style: TextStyle(
                              fontSize: 30, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                _progress(pct),
                _letterBar(current),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('Pagina $current',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Text('${store.countFor(current)} trovate su 22',
                          style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
                Expanded(child: _grid(current)),
                _bottomBar(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _progress(double pct) => Container(
        margin: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${store.total}',
                  style: const TextStyle(
                      color: AppColors.paper,
                      fontSize: 26,
                      fontWeight: FontWeight.w800)),
              const Text(' / $kTotalPairs sigle',
                  style: TextStyle(color: Color(0xFFB9B5AA), fontSize: 15)),
              const Spacer(),
              Text('$pct%',
                  style: const TextStyle(
                      color: AppColors.yellow, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: store.total / kTotalPairs,
              minHeight: 8,
              backgroundColor: const Color(0xFF3A3D45),
              color: AppColors.yellow,
            ),
          ),
        ]),
      );

  Widget _letterBar(String current) => SizedBox(
        height: 64,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          itemCount: store.letterOrder.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final l = store.letterOrder[i];
            final sel = l == current;
            final future = store.isFuture(l);
            final fg = sel
                ? Colors.white
                : (future ? AppColors.faded : AppColors.ink);
            return Material(
              color: sel
                  ? AppColors.blue
                  : (future ? Colors.transparent : Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                    color: sel
                        ? AppColors.blue
                        : (future ? AppColors.dashed : AppColors.line)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _current = l),
                child: SizedBox(
                  width: 46,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: fg)),
                      Text('${store.countFor(l)}/22',
                          style: TextStyle(
                              fontSize: 10,
                              color: sel
                                  ? const Color(0xFFDBE4FF)
                                  : (future
                                      ? AppColors.faded
                                      : AppColors.muted))),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _grid(String current) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: kLetters.length,
        itemBuilder: (context, i) {
          final pair = current + kLetters[i];
          final e = store.entryFor(pair);
          if (e == null) {
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => askSourceAndAdd(context, store, hintPair: pair),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.dashed, width: 2),
                ),
                child: Text(pair,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.faded)),
              ),
            );
          }
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => PhotoPage(store: store, pair: pair)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(fit: StackFit.expand, children: [
                Image.file(File(e.photoPath),
                    fit: BoxFit.cover, cacheWidth: 300),
                Positioned(
                  left: 5,
                  top: 5,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.yellow,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(pair,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800)),
                  ),
                ),
                if (store.photosFor(pair).length > 1)
                  Positioned(
                    right: 5,
                    bottom: 5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.photo_library,
                            size: 11, color: Colors.white),
                        const SizedBox(width: 3),
                        Text('${store.photosFor(pair).length}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
              ]),
            ),
          );
        },
      );

  Widget _bottomBar() => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE0DBCF))),
        ),
        child: Row(children: [
          Expanded(
            flex: 10,
            child: SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () =>
                    captureAndAdd(context, store, ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Carica foto'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.ink, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 13,
            child: SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: () =>
                    captureAndAdd(context, store, ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Scatta'),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ]),
      );
}
