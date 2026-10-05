import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_service.dart';
import 'package:pdf_nova/core/ai/ai_transports.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/features/ai/study_screen.dart';
import 'package:pdf_nova/features/ai/study_sets.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

AiCorpus book(int pages) => AiCorpus(
  ['course.pdf'],
  [
    [for (var i = 0; i < pages; i++) 'Chapter ${i + 1}. Topic number ${i + 1} explains principle ${i + 1} with several distinct supporting facts and examples for revision.'],
  ],
);

Map<String, Object?> items(Map<String, Object?> p, {int? level}) => {
  'items': [
    for (final c in (p['chunks'] as List).take(3)) {'front': 'Item from page ${(c as Map)['page']}', 'back': 'Answer', 'options': [], 'answer': null, 'level': level, 'chunk': c['id']},
  ],
};

Widget app(Widget child) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  test('every study mode has a name in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final k in StudyKind.values) {
        expect(studyKindLabel(l, k), isNotEmpty);
      }
    }
    expect({...learnKinds, ...practiseKinds}, StudyKind.values.toSet(), reason: 'every mode is offered');
  });

  test('long documents are covered evenly, not just the first pages', () {
    final c = book(200);
    final picked = coverPassages(c.passages, 6000);
    final pages = picked.map((p) => p.page).toList();
    expect(picked.fold(0, (a, p) => a + p.text.length), lessThanOrEqualTo(6000 + 200));
    expect(pages.first, lessThan(20));
    expect(pages.last, greaterThan(180), reason: 'the last chapters are in');
    expect(pages, orderedEquals([...pages]..sort()), reason: 'reading order kept');
    expect(coverPassages(book(3).passages, 6000), hasLength(3), reason: 'short scope: everything');
  });

  test('a short scope is one request with the mode, topic and count', () async {
    final t = MockAiTransport((task, p) => items(p));
    final r = await CloudAiProvider(t).generateStudyMaterial(book(3), StudyKind.compare, topic: 'principle 1 and principle 2', count: 6, locale: 'fr');
    expect(t.calls.single.$1, 'study');
    expect(t.calls.single.$2, containsPair('kind', 'compare'));
    expect(t.calls.single.$2, containsPair('topic', 'principle 1 and principle 2'));
    expect(t.calls.single.$2, containsPair('count', 6));
    expect(r.items.first.source!.page, isNotNull);
  });

  test('outline of a long document: one outline per part, then merged with the real pages', () async {
    final t = MockAiTransport((task, p) => items(p, level: p['partials'] == true ? 0 : 1));
    final r = await CloudAiProvider(t, maxChars: 2000).generateStudyMaterial(book(120), StudyKind.outline, locale: 'en');
    final parts = t.calls.where((c) => c.$2['partials'] == null).toList();
    expect(parts, hasLength(CloudAiProvider.studyParts));
    expect(t.calls.last.$2['partials'], isTrue);
    final lastPart = (parts.last.$2['chunks'] as List).map((c) => (c as Map)['page'] as int);
    expect(lastPart.reduce((a, b) => a > b ? a : b), greaterThan(100), reason: 'the end of the book is covered');
    expect(r.items.every((i) => i.level == 0), isTrue, reason: 'the merged outline is the result');
    expect(r.items.first.source, isNotNull);
  });

  test('flashcards of a long document: items from every part, pages never invented', () async {
    final t = MockAiTransport(
      (task, p) => {
        'items': [
          {'front': 'Real', 'back': 'x', 'options': [], 'answer': null, 'level': null, 'chunk': 0},
          {'front': 'Invented source', 'back': 'x', 'options': [], 'answer': null, 'level': null, 'chunk': 999},
        ],
      },
    );
    final r = await CloudAiProvider(t, maxChars: 2000).generateStudyMaterial(book(120), StudyKind.flashcards, locale: 'en');
    expect(t.calls, hasLength(CloudAiProvider.studyParts));
    expect(r.items.where((i) => i.front == 'Invented source').every((i) => i.source == null), isTrue);
  });

  test('Ask me: the answer is checked against the passages, verdict and missing points parsed', () async {
    final c = book(5);
    final t = MockAiTransport(
      (task, p) => {
        'score': 55,
        'verdict': 'partly',
        'feedback': 'Good start.',
        'missing': ['principle 3'],
        'chunk': 1,
      },
    );
    final a = await CloudAiProvider(t).assessAnswer(c, question: 'What is topic 2?', expected: 'Principle 2', answer: 'A principle', scope: c.passages.sublist(1, 3), locale: 'en');
    expect(t.calls.single.$1, 'study_assess');
    expect(t.calls.single.$2, allOf(containsPair('question', 'What is topic 2?'), containsPair('answer', 'A principle'), containsPair('expected', 'Principle 2')));
    expect((a.score, a.verdict), (55, 'partly'));
    expect(a.missing, ['principle 3']);
    expect(a.source!.page, 2);
  });

  test('saved study sets round-trip on the device', () async {
    final dir = await Directory.systemTemp.createTemp('study_sets');
    final store = StudySetStore(root: dir);
    await store.save(
      docId: 'd1',
      docName: 'course.pdf',
      kind: StudyKind.quiz,
      scope: 'Pages 1–5',
      items: const [
        StudyItem(front: 'Q?', back: 'Because', options: ['A', 'B'], answer: 1, source: SourceRef(0, 4)),
      ],
    );
    await store.save(
      docId: 'd2',
      docName: 'other.pdf',
      kind: StudyKind.outline,
      items: const [StudyItem(front: 'Topic', level: 0)],
    );
    final sets = await store.list(docId: 'd1');
    expect(sets.single.kind, StudyKind.quiz);
    final i = sets.single.items.single;
    expect((i.front, i.back, i.answer, i.source!.page), ('Q?', 'Because', 1, 4));
    expect(i.options, ['A', 'B']);
    await store.delete(sets.single.id);
    expect(await store.list(docId: 'd1'), isEmpty);
    expect(await store.list(), hasLength(1));
    await dir.delete(recursive: true);
  });

  testWidgets('exam mode hides answers until asked; sources open their page', (t) async {
    int? opened;
    await t.pumpWidget(
      app(
        StudyResultView(
          kind: StudyKind.exam,
          items: const [
            StudyItem(front: 'Define principle 1', back: 'It is the first rule.', source: SourceRef(0, 11)),
            StudyItem(front: 'Apply principle 2', back: 'Worked answer.'),
          ],
          onSource: (s) => opened = s.page,
        ),
      ),
    );
    expect(find.text('It is the first rule.'), findsNothing);
    expect(find.text('Show answer'), findsNWidgets(2));
    await t.tap(find.text('Show answer').first);
    await t.pump();
    expect(find.text('It is the first rule.'), findsOneWidget);
    await t.tap(find.text('Source: page 12'));
    expect(opened, 11);
    await t.tap(find.text('Show all answers'));
    await t.pump();
    expect(find.text('Worked answer.'), findsOneWidget);
  });

  testWidgets('outline and mind map are indented by level', (t) async {
    await t.pumpWidget(
      app(
        StudyResultView(
          kind: StudyKind.mindmap,
          items: const [
            StudyItem(front: 'Networking', level: 0),
            StudyItem(front: 'Transport layer', level: 1),
            StudyItem(front: 'TCP is reliable', level: 2),
          ],
          onSource: (_) {},
        ),
      ),
    );
    final x0 = t.getTopLeft(find.text('Networking')).dx, x1 = t.getTopLeft(find.text('Transport layer')).dx, x2 = t.getTopLeft(find.text('TCP is reliable')).dx;
    expect(x0 < x1 && x1 < x2, isTrue);
  });

  testWidgets('memory review: cards you knew leave the pile, missed ones come back', (t) async {
    await t.pumpWidget(
      app(
        StudyResultView(
          kind: StudyKind.review,
          items: const [
            StudyItem(front: 'Cue A', back: 'Fact A'),
            StudyItem(front: 'Cue B', back: 'Fact B'),
          ],
          onSource: (_) {},
        ),
      ),
    );
    await t.tap(find.text('Cue A'));
    await t.pump();
    await t.tap(find.text('I knew it'));
    await t.pump();
    expect(find.text('Cue A'), findsNothing);
    await t.tap(find.text('Cue B'));
    await t.pump();
    await t.tap(find.text('Again'));
    await t.pump();
    expect(find.text('You knew 1 of 2'), findsOneWidget);
    expect(find.text('Review the missed ones'), findsOneWidget);
  });
}
