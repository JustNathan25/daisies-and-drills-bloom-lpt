import '../models/bloom_models.dart';
import 'expanded/gened_expanded_questions.dart';
import 'expanded/majors_lang_math_questions.dart';
import 'expanded/majors_sci_soc_questions.dart';
import 'expanded/majors_val_mapeh_tle_questions.dart';
import 'expanded/profed_expanded_questions.dart';
import 'major_questions.dart';
import 'profed_gened_questions.dart';
import 'rich_study_modules.dart';

/// Authentic PRC BLEPT / LET (LPT) active-learning study modules and 502-item
/// board-style question bank organized by official PRC Enhanced TOS clusters,
/// GenEd subjects, and Areas of Specialization (Majorship).
abstract final class LptContentBank {
  /// Bundled offline Secondary majors (9 clusters in the 502-item offline bank).
  static const List<String> secondaryMajors = [
    'English',
    'Filipino',
    'Mathematics',
    'Biological Science',
    'Physical Science',
    'Social Studies',
    'Values Education',
    'MAPEH',
    'TLE / TVTEd',
  ];

  /// Elementary-level PRC pathways (BEEd Generalist + BECEd / BSNEd / BEEd Old).
  static const List<String> elementarySpecializations = [
    'Generalist',
    'Early Childhood Education',
    'Special Needs Education',
  ];

  /// All 15 Secondary-level PRC Res. No. 2053(A) specializations matching
  /// exact `public.lpt_questions.major_tag` values in Supabase.
  static const List<String> allSecondarySpecializations = [
    'English',
    'Filipino',
    'Mathematics',
    'Biological Science',
    'Physical Science',
    'Social Studies',
    'Values Education',
    'MAPEH',
    'Physical Education',
    'Culture and Arts Education',
    'Agriculture and Fishery Arts',
    'Home Economics',
    'Information and Communication Technology',
    'Industrial Arts',
    'TVTEd',
  ];

  /// All 17 strictly isolated PRC LET 2026–2027 specialization `major_tag`
  /// identifiers stored in Supabase `public.lpt_questions`.
  static const List<String> all17Specializations = [
    'Early Childhood Education',
    'Special Needs Education',
    ...allSecondarySpecializations,
  ];

  /// Active-learning PRC study lessons (6 concepts, side-by-side comparisons,
  /// mnemonics, common LET traps, tap-to-flip flashcards & inline quick checks).
  static const List<StudyModule> modules = richStudyModules;

  /// Full 502-item PRC LET board-style practice question bank:
  /// - 150 Professional Education (30 per official PRC TOS cluster × 5)
  /// - 100 General Education (20 per GenEd subject × 5)
  /// - 252 Secondary Education Majors (28 per major × 9)
  static const List<LptQuestion> questions = [
    ...profEdGenEdQuestions,
    ...profEdExpandedQuestions,
    ...genEdExpandedQuestions,
    ...majorQuestions,
    ...majorsLangMathQuestions,
    ...majorsSciSocQuestions,
    ...majorsValMapehTleQuestions,
  ];
}
