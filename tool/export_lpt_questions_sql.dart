import 'dart:convert';
import 'dart:io';
import 'package:bloom_lpt/data/lpt_content_bank.dart';

String _sqlStr(String? val) {
  if (val == null) return 'NULL';
  return "'${val.replaceAll("'", "''")}'";
}

/// Repeatable SQL seed exporter for `public.lpt_questions`.
/// Usage: `dart run tool/export_lpt_questions_sql.dart`
void main() {
  final questions = LptContentBank.questions;
  final outDir = Directory('supabase');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  const chunkSize = 50;
  final fullBuf = StringBuffer()
    ..writeln('-- Idempotent seed for Daisies&Drills: Bloom LPT (${questions.length} PRC LET questions)')
    ..writeln('-- Safe to re-run: ON CONFLICT (id) DO NOTHING preserves existing cloud edits.\n');

  var chunkIndex = 0;
  for (var start = 0; start < questions.length; start += chunkSize) {
    chunkIndex++;
    final end = (start + chunkSize).clamp(0, questions.length);
    final slice = questions.sublist(start, end);

    final chunkBuf = StringBuffer()
      ..writeln(
        'INSERT INTO public.lpt_questions '
        '(id, subject_name, sub_category, major_tag, topic, bloom_level, difficulty, tos_competency, source_author, review_status, prompt, choices, correct_index, rationale) VALUES',
      );

    for (var i = 0; i < slice.length; i++) {
      final q = slice[i];
      final choicesJson = jsonEncode(q.choices).replaceAll("'", "''");
      final sep = i == slice.length - 1 ? '' : ',';
      chunkBuf.writeln(
        '  (${_sqlStr(q.id)}, ${_sqlStr(q.subject.name)}, ${_sqlStr(q.subCategory)}, '
        '${_sqlStr(q.majorTag)}, ${_sqlStr(q.topic)}, ${_sqlStr(q.bloomLevel.name)}, '
        '${_sqlStr(q.difficulty.name)}, ${_sqlStr(q.tosCompetency)}, '
        '${_sqlStr(q.source)}, \'published\', ${_sqlStr(q.prompt)}, '
        '\'$choicesJson\'::jsonb, ${q.correctIndex}, ${_sqlStr(q.rationale)})$sep',
      );
    }
    chunkBuf.writeln('ON CONFLICT (id) DO NOTHING;\n');

    final chunkStr = chunkBuf.toString();
    fullBuf.write(chunkStr);
    File('supabase/seed_chunk_$chunkIndex.sql').writeAsStringSync(chunkStr);
  }

  File('supabase/seed_lpt_questions.sql').writeAsStringSync(fullBuf.toString());
  stdout.writeln(
    'Exported ${questions.length} questions to supabase/seed_lpt_questions.sql ($chunkIndex chunks).',
  );
}
