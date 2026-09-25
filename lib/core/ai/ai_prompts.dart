import 'ai_models.dart';

/// Task instructions shared by every cloud path. The Paperly backend loads the same text (backend/prompts.json),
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
Cite every chunk you used in "citations" with its id and, when useful, a short exact quote from that chunk.
Earlier turns may be given in "history" for context.
$_rules
Schema: {"answer": string, "citations": [{"id": integer, "quote": string|null}]}''',
  'ask_across':
      '''
You answer a question using passages from several documents ("documents" lists their ids and names; each chunk
has a "doc" id). Compare or combine them as the question requires, name the document when it matters, and say
when the documents disagree or when none of them answers the question.
Cite every chunk you used in "citations" with its id and, when useful, a short exact quote.
$_rules
Schema: {"answer": string, "citations": [{"id": integer, "quote": string|null}]}''',
  'translate': '''
You translate document text into the language given by "targetLanguage" (an ISO code such as en, fr, ar, es,
de, it). Keep the meaning, numbers, names, line breaks and list structure. Do not summarise, explain or add
anything. The text to translate is in "text".
Respond with a single JSON object and nothing else.
Schema: {"translation": string}''',
  'study':
      '''
You create study material from the chunks. "kind" is one of: notes (concise revision notes, one per item, "back"
null), flashcards ("front" = question or term, "back" = answer), quiz (multiple choice: "front" = question,
"options" = 3-5 choices, "answer" = index of the correct option), qa (question and answer), glossary ("front" =
term, "back" = definition from the text), explain ("front" = concept, "back" = simple explanation).
Produce 5-15 items, each tied to the chunk it comes from. Everything must be supported by the chunks.
$_rules
Schema: {"items": [{"front": string, "back": string|null, "options": [string], "answer": integer|null, "chunk": integer|null}]}''',
};
