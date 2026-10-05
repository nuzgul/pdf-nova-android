import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The fields an autofill profile can hold (kept on this device only, never synced).
const autofillKeys = ['fullName', 'firstName', 'lastName', 'email', 'phone', 'company', 'address', 'city', 'postcode', 'country'];

/// Which profile entry a form field asks for, from its name ("Applicant_Email", "zip", "Nom de famille"…); null when
/// it isn't one of them. Dates are filled with today's date by the screen ([isDateField]).
String? autofillKeyFor(String fieldName) {
  final n = fieldName.toLowerCase().replaceAll(RegExp(r'[_\-.]+'), ' ');
  bool has(String re) => RegExp(re).hasMatch(n);
  if (has(r'e ?mail|courriel|correo')) return 'email';
  if (has(r'phone|tel\b|mobile|téléphone|telefono|telefon')) return 'phone';
  if (has(r'first ?name|given|prénom|prenom|nombre(?! completo)|vorname')) return 'firstName';
  if (has(r'last ?name|surname|family|nom de famille|apellido|nachname|cognome')) return 'lastName';
  if (has(r'company|organi[sz]ation|business|employer|entreprise|société|empresa|firma|azienda')) return 'company';
  if (has(r'zip|postal|post ?code|code postal|plz|cap\b')) return 'postcode';
  if (has(r'city|town|ville|ciudad|stadt|città|citta')) return 'city';
  if (has(r'country|pays|país|pais|land\b|paese')) return 'country';
  if (has(r'address|street|adresse|dirección|direccion|straße|strasse|indirizzo')) return 'address';
  if (has(r'\bname\b|\bnom\b|full ?name|nombre completo|\bnome\b')) return 'fullName';
  return null;
}

bool isDateField(String fieldName) => RegExp(r'\bdate\b|\bdated?\b|datum|fecha|\bdata\b', caseSensitive: false).hasMatch(fieldName.replaceAll(RegExp(r'[_\-.]+'), ' '));

/// A local autofill profile: one JSON file in the app's private storage.
class AutofillProfileStore {
  AutofillProfileStore({Directory? root}) : _root = root;
  final Directory? _root;

  Future<File> _file() async => File(p.join((_root ?? await getApplicationSupportDirectory()).path, 'autofill_profile.json'));

  Future<Map<String, String>> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return {};
      final m = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      return {
        for (final k in autofillKeys)
          if (m[k] is String && (m[k] as String).isNotEmpty) k: m[k] as String,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, String> profile) async {
    final f = await _file();
    await f.parent.create(recursive: true);
    await f.writeAsString(
      jsonEncode({
        for (final e in profile.entries)
          if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
      }),
      flush: true,
    );
  }
}
