import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Prova a leggere una targa italiana (AA 123AA) dalla foto.
/// Restituisce null se non trova niente: l'utente la scrive a mano.
Future<String?> readPlate(String imagePath) async {
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result =
        await recognizer.processImage(InputImage.fromFilePath(imagePath));
    final candidates = <String>[
      ...result.blocks.expand((b) => b.lines).map((l) => l.text),
      result.text,
    ];
    final re = RegExp(r'([A-Z]{2})\s*(\d{3})\s*([A-Z]{2})');
    for (final raw in candidates) {
      final text = _fixCommonMistakes(raw.toUpperCase());
      final m = re.firstMatch(text);
      if (m != null) return '${m[1]} ${m[2]}${m[3]}';
    }
    return null;
  } catch (_) {
    return null;
  } finally {
    await recognizer.close();
  }
}

/// Toglie i caratteri che non c'entrano (trattini, punti, la "I" del bordo blu).
String _fixCommonMistakes(String s) =>
    s.replaceAll(RegExp(r'[^A-Z0-9 ]'), ' ').replaceAll(RegExp(r'\s+'), ' ');
