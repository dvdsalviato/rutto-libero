import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'models.dart';

/// Risultato della lettura: la targa trovata (o null) e il testo grezzo,
/// utile per capire cosa ha visto lo scanner quando non trova niente.
class OcrResult {
  OcrResult(this.plate, this.rawText, {this.error});
  final String? plate;
  final String rawText;
  final String? error;
}

const _digitToLetter = {
  '0': 'D', '8': 'B', '5': 'S', '2': 'Z', '6': 'G', '4': 'A', '7': 'T',
};
const _letterToDigit = {
  'O': '0', 'Q': '0', 'D': '0', 'U': '0', 'I': '1', 'L': '1', 'J': '1',
  'Z': '2', 'S': '5', 'B': '8', 'G': '6', 'A': '4', 'T': '7',
};

/// Prova a leggere una targa italiana (AA 123AA) dalla foto.
Future<OcrResult> readPlate(String imagePath) async {
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result =
        await recognizer.processImage(InputImage.fromFilePath(imagePath));
    final lines = <String>[
      for (final b in result.blocks)
        for (final l in b.lines) l.text,
    ];
    final raw = lines.join(' ');
    return OcrResult(findPlate([...lines, raw]), raw);
  } catch (e) {
    return OcrResult(null, '', error: e.toString());
  } finally {
    await recognizer.close();
  }
}

/// Cerca una targa nei testi letti, correggendo gli scambi tipici
/// (8/B, 0/D, 5/S, 2/Z...).
String? findPlate(List<String> texts) {
  // 1) corrispondenza esatta
  final exact = RegExp(r'([A-Z]{2})\s*(\d{3})\s*([A-Z]{2})');
  for (final t in texts) {
    final m = exact.firstMatch(_clean(t));
    if (m != null && isValidPair(m[1]!)) return '${m[1]} ${m[2]}${m[3]}';
  }
  // 2) finestre di 7 caratteri con correzione lettere/numeri
  for (final t in texts) {
    final compact = _clean(t).replaceAll(' ', '');
    for (var i = 0; i + 7 <= compact.length; i++) {
      final fixed = _fixWindow(compact.substring(i, i + 7));
      if (fixed != null) return fixed;
    }
  }
  return null;
}

String _clean(String s) => s
    .toUpperCase()
    .replaceAll(RegExp(r'[^A-Z0-9]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ');

String? _fixWindow(String w) {
  final b = StringBuffer();
  for (var i = 0; i < 7; i++) {
    final c = w[i];
    final wantLetter = i < 2 || i > 4;
    if (wantLetter) {
      final l = RegExp(r'[A-Z]').hasMatch(c) ? c : _digitToLetter[c];
      if (l == null || !kLetters.contains(l)) return null;
      b.write(l);
    } else {
      final d = RegExp(r'\d').hasMatch(c) ? c : _letterToDigit[c];
      if (d == null) return null;
      b.write(d);
    }
  }
  final s = b.toString();
  // almeno 5 caratteri su 7 devono essere già giusti, per non inventare
  var same = 0;
  for (var i = 0; i < 7; i++) {
    if (s[i] == w[i]) same++;
  }
  if (same < 5) return null;
  return '${s.substring(0, 2)} ${s.substring(2, 5)}${s.substring(5)}';
}
