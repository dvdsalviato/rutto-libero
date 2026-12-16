import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';

/// Salva l'album sul telefono: le foto in una cartella dell'app,
/// i dati in un file JSON. Ogni coppia può avere più foto:
/// la prima della lista è la copertina mostrata nell'album.
class AlbumStore extends ChangeNotifier {
  final List<PlateEntry> _all = [];
  late Directory _dir;
  bool loaded = false;

  Set<String> get _pairs => _all.map((e) => e.pair).toSet();

  /// Numero di coppie diverse trovate.
  int get total => _pairs.length;

  /// Tutte le foto di una coppia, copertina per prima.
  List<PlateEntry> photosFor(String pair) =>
      _all.where((e) => e.pair == pair).toList();

  /// La copertina della coppia (null se non trovata).
  PlateEntry? entryFor(String pair) {
    for (final e in _all) {
      if (e.pair == pair) return e;
    }
    return null;
  }

  int countFor(String letter) =>
      _pairs.where((p) => p.startsWith(letter)).length;

  /// La lettera più recente trovata finora (di default H).
  String get newestLetter {
    var newest = 'H';
    for (final p in _pairs) {
      if (p.isEmpty) continue;
      if (kLetters.indexOf(p[0]) > kLetters.indexOf(newest)) newest = p[0];
    }
    return newest;
  }

  /// Ordine della barra: dalla più recente indietro fino alla A,
  /// poi le lettere che ancora non circolano.
  List<String> get letterOrder {
    final i = kLetters.indexOf(newestLetter);
    return [
      ...kLetters.sublist(0, i + 1).reversed,
      ...kLetters.sublist(i + 1),
    ];
  }

  bool isFuture(String letter) =>
      kLetters.indexOf(letter) > kLetters.indexOf(newestLetter);

  File get _dataFile => File('${_dir.path}/album.json');

  Future<void> load() async {
    _dir = await getApplicationDocumentsDirectory();
    await Directory('${_dir.path}/foto').create(recursive: true);
    if (await _dataFile.exists()) {
      try {
        final list = jsonDecode(await _dataFile.readAsString()) as List;
        for (final j in list) {
          final e = PlateEntry.fromJson(Map<String, dynamic>.from(j as Map));
          if (await File(e.photoPath).exists()) _all.add(e);
        }
      } catch (_) {
        // file rovinato: si riparte da vuoto
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final list = _all.map((e) => e.toJson()).toList();
    await _dataFile.writeAsString(jsonEncode(list));
  }

  Future<String> _copyPhoto(String sourcePath) async {
    final name = 'targa_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final dest = '${_dir.path}/foto/$name';
    await File(sourcePath).copy(dest);
    return dest;
  }

  Future<void> _deleteFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  /// Aggiunge una foto: se la coppia c'è già, si somma alle altre.
  Future<PlateEntry> add(String plate, String sourcePhotoPath) async {
    final photo = await _copyPhoto(sourcePhotoPath);
    final e = PlateEntry(
      plate: formatPlate(plate),
      photoPath: photo,
      addedAt: DateTime.now(),
    );
    _all.add(e);
    await _save();
    notifyListeners();
    return e;
  }

  /// Corregge il testo della targa; se cambia coppia, la foto si sposta
  /// lì (senza cancellare le foto già presenti in quella casella).
  Future<void> rename(PlateEntry e, String newPlate) async {
    e.plate = formatPlate(newPlate);
    await _save();
    notifyListeners();
  }

  Future<void> replacePhoto(PlateEntry e, String sourcePhotoPath) async {
    final photo = await _copyPhoto(sourcePhotoPath);
    await _deleteFile(e.photoPath);
    e.photoPath = photo;
    await _save();
    notifyListeners();
  }

  /// Rende questa foto la copertina della sua coppia.
  Future<void> setCover(PlateEntry e) async {
    if (!_all.remove(e)) return;
    _all.insert(0, e);
    await _save();
    notifyListeners();
  }

  Future<void> remove(PlateEntry e) async {
    if (_all.remove(e)) await _deleteFile(e.photoPath);
    await _save();
    notifyListeners();
  }
}
