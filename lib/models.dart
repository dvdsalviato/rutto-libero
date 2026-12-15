/// Lettere usate nelle targhe italiane (niente I, O, Q, U).
const List<String> kLetters = [
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L',
  'M', 'N', 'P', 'R', 'S', 'T', 'V', 'W', 'X', 'Y', 'Z',
];

const int kTotalPairs = 22 * 22;

/// Una targa trovata, con la sua foto.
class PlateEntry {
  PlateEntry({
    required this.plate,
    required this.photoPath,
    required this.addedAt,
  });

  String plate;
  String photoPath;
  DateTime addedAt;

  /// Le prime due lettere della targa, es. "HB".
  String get pair => pairOf(plate);

  Map<String, dynamic> toJson() => {
        'plate': plate,
        'photoPath': photoPath,
        'addedAt': addedAt.toIso8601String(),
      };

  factory PlateEntry.fromJson(Map<String, dynamic> j) => PlateEntry(
        plate: j['plate'] as String,
        photoPath: j['photoPath'] as String,
        addedAt: DateTime.tryParse(j['addedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Ricava la coppia di lettere iniziali da una targa scritta a mano.
String pairOf(String plate) {
  final letters = plate.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
  return letters.length >= 2 ? letters.substring(0, 2) : letters;
}

/// True se la coppia usa solo lettere valide per le targhe italiane.
bool isValidPair(String pair) =>
    pair.length == 2 &&
    kLetters.contains(pair[0]) &&
    kLetters.contains(pair[1]);

/// Formatta una targa come "HB 482KT" quando possibile.
String formatPlate(String raw) {
  final clean = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  final m = RegExp(r'^([A-Z]{2})(\d{3})([A-Z]{2})$').firstMatch(clean);
  if (m != null) return '${m[1]} ${m[2]}${m[3]}';
  return raw.toUpperCase().trim();
}
