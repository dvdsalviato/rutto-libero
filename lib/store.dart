import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';

/// Salva l'album sul telefono: le foto in una cartella dell'app,
/// i dati in un file JSON.
class AlbumStore extends ChangeNotifier {
  final Map<String, PlateEntry> _byPair = {};
  late Directory _dir;
  bool loaded = false;

  Map<String, PlateEntry> get entries => Map.unmodifiable(_byPair);
  int get total => _byPair.length;

  PlateEntry? entryFor(String pair) => _byPair[pair];

  int countFor(String letter) =>
      _byPair.keys.where((p) => p.startsWith(letter)).length;

  /// La lettera più recente trovata finora (di default H).
  String get newestLetter {
    var newest = 'H';
    for (final p in _byPair.keys) {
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
          if (await File(e.photoPath).exists()) _byPair[e.pair] = e;
        }
      } catch (_) {
        // file rovinato: si riparte da vuoto
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final list = _byPair.values.map((e) => e.toJson()).toList();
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

  /// Aggiunge (o sostituisce) la targa nella sua casella.
  Future<void> add(String plate, String sourcePhotoPath) async {
    final p = pairOf(plate);
    final photo = await _copyPhoto(sourcePhotoPath);
    final old = _byPair[p];
    if (old != null) await _deleteFile(old.photoPath);
    _byPair[p] = PlateEntry(
      plate: formatPlate(plate),
      photoPath: photo,
      addedAt: DateTime.now(),
    );
    await _save();
    notifyListeners();
  }

  /// Corregge il testo della targa; se cambia coppia, la sposta.
  Future<void> rename(String oldPair, String newPlate) async {
    final e = _byPair.remove(oldPair);
    if (e == null) return;
    e.plate = formatPlate(newPlate);
    final displaced = _byPair[e.pair];
    if (displaced != null) await _deleteFile(displaced.photoPath);
    _byPair[e.pair] = e;
    await _save();
    notifyListeners();
  }

  Future<void> replacePhoto(String pair, String sourcePhotoPath) async {
    final e = _byPair[pair];
    if (e == null) return;
    final photo = await _copyPhoto(sourcePhotoPath);
    await _deleteFile(e.photoPath);
    e.photoPath = photo;
    await _save();
    notifyListeners();
  }

  Future<void> remove(String pair) async {
    final e = _byPair.remove(pair);
    if (e != null) await _deleteFile(e.photoPath);
    await _save();
    notifyListeners();
  }
}
