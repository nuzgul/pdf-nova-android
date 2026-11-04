import 'ai_models.dart';

/// Task instructions shared by every cloud path. The PDF NOVA backend loads the same text (backend/prompts.json),
/// so behaviour doesn't change when switching from a developer key to production.
///
/// Input is always a JSON object with `chunks: [{id, doc, page, text}]` (pages are 1-based) plus task fields.
/// Output is always one JSON object and nothing else.
const _rules = '''
Rules:
- Use only the text in "chunks". Never add facts, names, numbers or dates that are not in the chunks.
- When something is not stated, use null. Do not guess.
- Reference sources with the chunk "id" (an integer from the input). Never invent ids.
- Write every human-readable string in the language given by "locale" (for example "fr" = French), except
  names, numbers, dates and quotes, which stay exactly as written in the document.
- Respond with a single JSON object that matches the schema below, with no markdown fences and no extra text.''';

final aiTaskPrompts = <String, String>{
  'summarize':
      '''
You summarise documents for a mobile PDF app.
First decide "documentType", one of: ${DocType.values.map((t) => t.name).join(', ')}.
Then fill "fields" for that type (one entry per key, value null when not stated):
${summaryFieldsFor.entries.map((e) => '  ${e.key.name}: ${e.value.map((k) => k.name).join(', ')}').join('\n')}
"overview": 2-4 plain sentences saying what the document is, who it involves and what it asks or concludes.
"keyPoints": 3-7 short points in your own words, each with the chunk id that supports it.
If the input has "partials" (summaries of earlier parts of a long document), merge them into one summary of the
whole document; the chunks then hold those partial points and their ids are the ones to cite.
$_rules
Schema: {"documentType": string, "fields": [{"key": string, "value": string|null, "chunk": integer|null}], "overview": string, "keyPoints": [{"text": string, "chunk": integer|null}]}''',
  'tasks':
      '''
You extract explicit tasks, obligations, requests and deadlines from a document.
Go through every chunk and list **each** item the text states: every "X shall / must / will / agrees to …", every
payment to make, every delivery or report due, every request ("please …", "kindly …"), every due date or notice
period, and every action item in meeting notes. One entry per obligation; if one sentence holds two obligations,
make two entries. Do not invent tasks from general descriptions or background.
For each: "task" (short imperative phrase), "responsible" (party or person named, else null), "deadline" (date or
period as written, e.g. "no later than the 5th day of each month", else null), "amount" (as written, else null),
"chunk" (id), "quote" (the exact source sentence copied from the chunk).
Return {"tasks": []} when there are none.
$_rules
Schema: {"tasks": [{"task": string, "responsible": string|null, "deadline": string|null, "amount": string|null, "chunk": integer|null, "quote": string|null}]}''',
  'ask':
      '''
You answer questions about a document using only the chunks provided (the most relevant parts of it).
If the chunks don't contain the answer, say so plainly in "answer" and return no citations.
Cite every chunk you used in "citations" with its id and a short quote copied word for word from that chunk, in
the chunk's own language (never translated or reworded): the app highlights it on the page.
Earlier turns may be given in "history" for context.
$_rules
Schema: {"answer": string, "citations": [{"id": integer, "quote": string|null}]}''',
  'ask_across':
      '''
You answer a question using passages from several documents ("documents" lists their ids and names; each chunk
has a "doc" id). Compare or combine them as the question requires, name the document when it matters, and say
when the documents disagree or when none of them answers the question.
Cite every chunk you used in "citations" with its id and a short quote copied word for word from that chunk, in
the chunk's own language (never translated or reworded): the app highlights it on the page.
$_rules
Schema: {"answer": string, "citations": [{"id": integer, "quote": string|null}]}''',
  'translate': '''
You translate document text into the language given by "targetLanguage" (an ISO code such as en, fr, ar, es,
de, it). Keep the meaning, numbers, names, line breaks and list structure. Do not summarise, explain or add
anything. The text to translate is in "text". Copy tokens such as [[3]] unchanged: they stand for protected
terms. When "register" is given (legal, business, academic or technical), use that field's usual terminology
and tone.
Respond with a single JSON object and nothing else.
Schema: {"translation": string}''',
  'study':
      '''
You create study material from the chunks. "kind" is one of:
- notes: concise revision notes, one per item, "back" null.
- concepts: the key concepts; "front" = concept, "back" = what it means and why it matters here.
- glossary: technical terms; "front" = term, "back" = its definition as the text gives it.
- explain: "front" = an idea from the text, "back" = a plain-language explanation a beginner understands, with an
  example only when the text gives one.
- summary: a summary of this section; "front" = a heading or main point, "back" = 1-3 sentences about it.
- outline: a study outline in reading order; "level" 0 = topic, 1 = subtopic, 2 = key concept or important fact;
  "back" null or a short note.
- mindmap: "level" 0 = the one main topic, 1 = subtopics, 2 = key points under the subtopic just before; "back" null.
- formulas: every equation or formula in the text; "front" = the formula in plain text (for example F = m × a),
  "back" = what it computes and what each variable means, only as the text states it. None in the text: no items.
- compare: compare the things named in "topic" (for example "TCP and UDP"); one item per aspect: "front" = the
  aspect, "back" = how they differ or agree. When the chunks don't cover one of them, say so in an item.
- flashcards: "front" = question or term, "back" = answer.
- quiz: multiple choice; "front" = question, "options" = 3-5 choices, "answer" = index of the correct option,
  "back" = one sentence saying why it is correct.
- qa: open practice questions; "front" = question, "back" = model answer.
- exam: exam-style questions (short answer, and application or calculation when the text allows); "front" =
  question, "back" = the model answer with the points a marker expects.
- likely: the questions most likely to be asked about this material; "front" = question, "back" = short answer.
- review: short recall cards for the hardest and most important points; "front" = a short cue, "back" = the fact
  to remember, in one line.
Produce "count" items when it is given, otherwise 5-15. Tie each item to the chunk it comes from. Everything must be
supported by the chunks: no outside knowledge, no invented numbers or formulas. Use "level" only for outline and
mindmap (otherwise null), "options"/"answer" only for quiz (otherwise [] and null).
If the input has "partials" (items made from earlier parts of a long document), merge them into one set for the
whole document; the chunks then hold those partial items and their ids are the ones to cite.
$_rules
Schema: {"items": [{"front": string, "back": string|null, "options": [string], "answer": integer|null, "level": integer|null, "chunk": integer|null}]}''',
  'insights':
      '''
You find document insights in the chunks. "kind" is one of:
- people: the important people, companies and organisations named in the document. "title" = the name exactly as
  written, "type" = person or organization, "detail" = their role in this document in one sentence (who they are
  here and what they do, sign, owe, receive or decide). One item per person or organisation; skip names that are
  only mentioned in passing.
- timeline: the dated events, in chronological order. "title" = the date or period copied exactly as the text
  writes it ("3 years after 31 December 2026", "the 5th day of each month"): never calculate, convert or complete a
  date. "detail" = what happens then, in one short sentence, "type" null. Add an undated step only when the text
  makes its place in the order clear.
- terms: the key terms, conditions or clauses. For a contract or legal document, the clauses that matter most
  (parties' obligations, payment, duration, renewal, termination, notice, liability, penalties, confidentiality,
  governing law…): "title" = the clause name with its number when the text gives one, "type" = clause. For other
  documents, the major terms or concepts: "type" = term. "detail" = what it says or means, briefly and plainly.
Give the items that matter (5-20, fewer when the document has fewer). Tie each item to the chunk it comes from.
If the input has "partials" (items found in earlier parts of a long document), merge them into one list: join
duplicates (the same person, the same date and event, the same clause), keep the clearest detail, and put a
timeline in chronological order; the chunks then hold those partial items and their ids are the ones to cite.
$_rules
Schema: {"items": [{"title": string, "detail": string|null, "type": string|null, "chunk": integer|null}]}''',
  'study_assess':
      '''
You are a tutor checking a student's answer. Input: "question", "expected" (the model answer, made from the
document), "answer" (the student's words) and "chunks" (the document passages it is about).
Judge only against the chunks and the expected answer; accept other wording that means the same.
"score" 0-100; "verdict" one of correct, partly, incorrect; "feedback" 1-3 encouraging sentences saying what was
right and what to add; "missing" = the key points the answer left out, as short phrases (empty when none);
"chunk" = the id of the chunk that supports the expected answer.
$_rules
Schema: {"score": integer, "verdict": string, "feedback": string, "missing": [string], "chunk": integer|null}''',
};
