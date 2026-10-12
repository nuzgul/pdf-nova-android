import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

void main() {
  // French puts 0 in the "one" plural category: an "=1{1 …}" branch used to print "1 tâche trouvée" for none (device QA-002).
  test('French plurals never print 1 for zero', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    expect(fr.aiTasksCount(0), '0 tâche trouvée');
    expect(fr.filesCount(0), '0 fichier');
    expect(fr.filesCount(1), '1 fichier');
    expect(fr.compareChanges(0), '0 modification');
  });
}
