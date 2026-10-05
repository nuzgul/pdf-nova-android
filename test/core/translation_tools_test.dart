import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/translation_tools.dart';

void main() {
  test('source language guess', () {
    expect(detectLanguage('The Licensee shall indemnify the Licensor and hold harmless for all claims of this agreement.'), 'en');
    expect(detectLanguage('Le titulaire de la licence est responsable des dommages et des frais pour une durée de deux ans.'), 'fr');
    expect(detectLanguage('Optimización de las rutas logísticas y mitigación de los riesgos para el año en curso.'), 'es');
    expect(detectLanguage('يلتزم المرخص له بتعويض المرخص عن جميع المطالبات والأضرار الناتجة عن هذا العقد'), 'ar');
    expect(detectLanguage('OK'), isNull);
  });

  test('glossary and entities survive a round trip through tokens', () {
    const src = 'Contact ACME Corp at legal@acme.com before paying \$1,250.00 to ACME.';
    final l = lockTerms(src, ['ACME Corp', 'ACME']);
    expect(l.text, isNot(contains('acme.com')));
    expect(l.text, isNot(contains('ACME')));
    expect(l.text, contains('[[1]]'));
    // A model echoes the tokens (possibly with spaces) inside its translation.
    final translated = l.text.replaceAll('Contact', 'Contactez').replaceAll('[[2]]', '[[ 2 ]]');
    expect(unlockTerms(translated, l.locked), 'Contactez ACME Corp at legal@acme.com before paying \$1,250.00 to ACME.');
  });

  test('paragraph pairing', () {
    expect(pairParagraphs('A\n\nB', 'a\n\nb'), [('A', 'a'), ('B', 'b')]);
    expect(pairParagraphs('A\n\nB', 'ab'), [('A\n\nB', 'ab')]);
  });
}
