import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'theme.dart';

/// Finestra con la targa letta dallo scanner, sempre modificabile.
/// Restituisce il testo confermato, oppure null se annullato.
Future<String?> showPlateDialog(
  BuildContext context, {
  required AlbumStore store,
  required String initial,
  String? ignorePair,
  String title = 'Targa letta',
  String confirmLabel = 'Aggiungi all\'album',
  String? note,
}) {
  final controller = TextEditingController(text: initial);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
      child: StatefulBuilder(builder: (ctx, setState) {
        final pair = pairOf(controller.text);
        final valid = isValidPair(pair);
        final already = valid && pair != ignorePair && store.entryFor(pair) != null;
        String status;
        Color statusColor;
        if (pair.length < 2) {
          status = 'Scrivi almeno le prime due lettere';
          statusColor = AppColors.muted;
        } else if (!valid) {
          status = 'Le targhe non usano I, O, Q, U';
          statusColor = Colors.red.shade700;
        } else if (already) {
          status = 'Ce l\'hai già: la aggiungo alle altre foto';
          statusColor = AppColors.muted;
        } else {
          status = 'Nuova! Manca all\'album';
          statusColor = AppColors.blue;
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Se lo scanner ha sbagliato, correggila qui.',
                style: TextStyle(color: AppColors.muted)),
            if (note != null) ...[
              const SizedBox(height: 8),
              Text(note,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.faded)),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: initial.isEmpty,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                LengthLimitingTextInputFormatter(10),
                _UpperCase(),
              ],
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1.5),
              decoration: InputDecoration(
                hintText: 'AB 123CD',
                filled: true,
                fillColor: Colors.white,
                suffixIcon: const Icon(Icons.edit_outlined),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.yellow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(pair.isEmpty ? '--' : pair,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(status,
                    style: TextStyle(
                        color: statusColor, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: valid
                    ? () => Navigator.pop(ctx, controller.text.trim())
                    : null,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(confirmLabel,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annulla'),
            ),
          ],
        );
      }),
    ),
  );
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
          TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
