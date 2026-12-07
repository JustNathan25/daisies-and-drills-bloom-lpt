import '../models/bloom_models.dart';

/// Official LET / LEPT degree options presented in Step 1 of Degree Selection.
/// Each option pairs its prominent acronym with its complete official degree name.
enum LetDegree {
  beed(
    acronym: 'BEEd',
    fullName: 'Bachelor of Elementary Education',
    storageCode: 'BEED',
    requiresCurriculumStep: true,
  ),
  beced(
    acronym: 'BECEd',
    fullName: 'Bachelor of Early Childhood Education',
    storageCode: 'BECED',
    requiresCurriculumStep: false,
  ),
  bsned(
    acronym: 'BSNEd',
    fullName: 'Bachelor of Special Needs Education',
    storageCode: 'BSNED',
    requiresCurriculumStep: false,
  ),
  bsed(
    acronym: 'BSEd',
    fullName: 'Bachelor of Secondary Education',
    storageCode: 'BSED',
    requiresCurriculumStep: true,
  ),
  bped(
    acronym: 'BPEd',
    fullName: 'Bachelor of Physical Education',
    storageCode: 'BPED',
    requiresCurriculumStep: false,
  ),
  bcaed(
    acronym: 'BCAEd',
    fullName: 'Bachelor of Culture and Arts Education',
    storageCode: 'BCAED',
    requiresCurriculumStep: false,
  ),
  btled(
    acronym: 'BTLEd',
    fullName: 'Bachelor of Technology and Livelihood Education',
    storageCode: 'BTLED',
    requiresCurriculumStep: true,
  ),
  btvted(
    acronym: 'BTVTEd',
    fullName: 'Bachelor of Technical-Vocational Teacher Education',
    storageCode: 'BTVTED',
    requiresCurriculumStep: false,
  ),
  otherNotSure(
    acronym: 'Other / Not Sure',
    fullName: 'My degree is not listed or I am not sure yet',
    storageCode: 'OTHER',
    requiresCurriculumStep: false,
  );

  const LetDegree({
    required this.acronym,
    required this.fullName,
    required this.storageCode,
    required this.requiresCurriculumStep,
  });

  final String acronym;
  final String fullName;
  final String storageCode;

  /// Only true for degrees where curriculum (Old vs Current) alters the
  /// applicable PRC examination pathway (BEEd, BSEd, BTLEd).
  final bool requiresCurriculumStep;

  static LetDegree fromStorageCode(String? code) {
    final normalized = code?.trim().toUpperCase() ?? '';
    for (final d in LetDegree.values) {
      if (d.storageCode == normalized) return d;
    }
    return LetDegree.otherNotSure;
  }
}

/// Curriculum options shown conditionally in Step 2 (BEEd, BSEd, BTLEd only).
enum LetCurriculum {
  current(
    label: 'Current Curriculum',
    subtitle: 'CMO 74–80, s. 2017 & aligned PRC Res. 2053(A), s. 2025',
    storageCode: 'current',
  ),
  old(
    label: 'Old Curriculum',
    subtitle: 'Pre-2018 teacher education curriculum',
    storageCode: 'old',
  ),
  notSure(
    label: 'Not Sure',
    subtitle: 'Flag for clarification — we will not guess your pathway',
    storageCode: 'notSure',
  );

  const LetCurriculum({
    required this.label,
    required this.subtitle,
    required this.storageCode,
  });

  final String label;
  final String subtitle;
  final String storageCode;

  static LetCurriculum? fromStorageCode(String? code) {
    final normalized = code?.trim() ?? '';
    for (final c in LetCurriculum.values) {
      if (c.storageCode == normalized) return c;
    }
    return null;
  }
}

/// Resolved PRC LET / LEPT examination pathway produced by [LetPathwayResolver].
class LetExamPathwayAssignment {
  const LetExamPathwayAssignment({
    required this.pathwayId,
    required this.degree,
    required this.curriculum,
    required this.displaySpecialization,
    required this.level,
    required this.educationCourse,
    required this.majorForProfile,
    required this.contentMajorTag,
    this.diagnosticSpecializationTag,
    required this.pathwayTitle,
    required this.components,
    required this.needsClarification,
    this.clarificationNote,
    this.needsContentBankReview = false,
    this.contentReviewNote,
  });

  /// Canonical unique identifier for this PRC LET examination pathway
  /// (e.g., `bsed_current_mathematics`, `bsed_old_mapeh`, `btled_current_home_economics`,
  /// `btvted`, `beced`, `bsned`, `beed_current_generalist`, `other_clarification`).
  final String pathwayId;

  final LetDegree degree;
  final LetCurriculum? curriculum;

  /// Human-readable specialization / degree-specific pathway label (null if none/undecided).
  final String? displaySpecialization;

  /// Underlying PRC blueprint level for scoring/weights (`elementary` vs `secondary`).
  final LptLevel level;

  /// Canonical storage code saved in `education_course` (e.g., `BSED`, `BEED`, `BTLED`).
  final String educationCourse;

  /// Label stored in profile `major` (never silently defaulted to `English`).
  final String majorForProfile;

  /// Tag used to filter `LptContentBank` specialization questions & reviewers.
  /// `null` when no specialization bank should be loaded (e.g., BEEd Generalist,
  /// undecided / Not Sure, or pathways awaiting dedicated PRC specialization banks).
  final String? contentMajorTag;

  /// Strict specialization tag eligible for Stage 4 Initial Diagnostic selection.
  /// Remains `null` whenever a pathway's specialization items are not yet cleanly
  /// separated from other degrees (e.g., BTLEd vs BTVTEd, BPEd/BCAEd vs MAPEH,
  /// BECEd/BSNEd/BEEd Old ECE-SNE), preventing cross-pathway contamination.
  final String? diagnosticSpecializationTag;

  /// Clear examination pathway title displayed on the Summary screen.
  final String pathwayTitle;

  /// Applicable examination components (e.g., GenEd, ProfEd, Specialization).
  final List<String> components;

  /// True when the learner selected "Other / Not Sure" or "Curriculum: Not Sure".
  final bool needsClarification;
  final String? clarificationNote;

  /// True when the official PRC pathway requires a dedicated specialization bank
  /// not yet separated in `LptContentBank` (flagged for review instead of inventing).
  final bool needsContentBankReview;
  final String? contentReviewNote;

  bool get hasSpecializationComponent => components.length >= 3;
}

/// Centralized PRC Resolution No. 2053(A), s. 2025 examination pathway resolver.
///
/// Design guarantees:
/// - Never invents, renames, or adds unverified majors.
/// - Never auto-assigns `English` or any default major.
/// - Never guesses when the user selects `Other / Not Sure` or `Curriculum: Not Sure`.
abstract final class LetPathwayResolver {
  // Predefined BSEd majors (Current Curriculum: 7 majors; MAPEH is Old Curriculum only)
  static const List<String> bsedCurrentMajors = [
    'English',
    'Filipino',
    'Mathematics',
    'Biological Science',
    'Physical Science',
    'Social Studies',
    'Values Education',
  ];

  // Predefined BSEd majors (Old Curriculum: includes MAPEH)
  static const List<String> bsedOldMajors = [
    'English',
    'Filipino',
    'Mathematics',
    'Biological Science',
    'Physical Science',
    'Social Studies',
    'Values Education',
    'MAPEH',
  ];

  // Predefined BTLEd specializations
  static const List<String> btledSpecializations = [
    'Agriculture and Fishery Arts',
    'Home Economics',
    'Information and Communication Technology',
    'Industrial Arts',
  ];

  // Predefined BEEd Old-Curriculum specializations
  static const List<String> beedOldSpecializations = [
    'Early Childhood Education',
    'Special Needs Education',
    'No Specialization / Other',
  ];

  /// Returns true if Step 2 (Curriculum) affects the examination pathway for [degree].
  static bool needsCurriculumStep(LetDegree degree) =>
      degree.requiresCurriculumStep;

  /// Returns the exact predefined Step 3 options for `(degree, curriculum)`.
  /// Returns an empty list when Step 3 must be skipped.
  static List<String> specializationsFor(
    LetDegree degree,
    LetCurriculum? curriculum,
  ) {
    if (curriculum == LetCurriculum.notSure) return const [];
    return switch (degree) {
      LetDegree.beed => curriculum == LetCurriculum.old
          ? beedOldSpecializations
          : const [],
      LetDegree.bsed => curriculum == LetCurriculum.old
          ? bsedOldMajors
          : (curriculum == LetCurriculum.current
              ? bsedCurrentMajors
              : const []),
      LetDegree.btled =>
        (curriculum == LetCurriculum.current || curriculum == LetCurriculum.old)
            ? btledSpecializations
            : const [],
      LetDegree.beced ||
      LetDegree.bsned ||
      LetDegree.bped ||
      LetDegree.bcaed ||
      LetDegree.btvted ||
      LetDegree.otherNotSure =>
        const [],
    };
  }

  static bool needsSpecializationStep(
    LetDegree degree,
    LetCurriculum? curriculum,
  ) =>
      specializationsFor(degree, curriculum).isNotEmpty;

  static String _slug(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  /// Resolves the complete PRC LET / LEPT examination pathway and content mapping.
  static LetExamPathwayAssignment resolve({
    required LetDegree degree,
    LetCurriculum? curriculum,
    String? specialization,
  }) {
    // 1. Other / Not Sure -> Never guess; flag for clarification & assign universal core.
    if (degree == LetDegree.otherNotSure) {
      return const LetExamPathwayAssignment(
        pathwayId: 'other_clarification',
        degree: LetDegree.otherNotSure,
        curriculum: null,
        displaySpecialization: null,
        level: LptLevel.elementary,
        educationCourse: 'OTHER',
        majorForProfile: 'Pending Clarification',
        contentMajorTag: null,
        diagnosticSpecializationTag: null,
        pathwayTitle: 'Core LET Foundation (Clarification Needed)',
        components: [
          'General Education (Core)',
          'Professional Education (Core)',
        ],
        needsClarification: true,
        clarificationNote:
            'No specialization was guessed. Verify your degree and PRC exam track from your TOR or PRC notice, then update anytime in Profile.',
      );
    }

    // 2. Any curriculum-sensitive degree where user selected "Not Sure" -> Flag, do not guess.
    if (degree.requiresCurriculumStep && curriculum == LetCurriculum.notSure) {
      return LetExamPathwayAssignment(
        pathwayId: '${_slug(degree.storageCode)}_curriculum_clarification',
        degree: degree,
        curriculum: LetCurriculum.notSure,
        displaySpecialization: null,
        level: LptLevel.elementary,
        educationCourse: degree.storageCode,
        majorForProfile: 'Pending Clarification',
        contentMajorTag: null,
        diagnosticSpecializationTag: null,
        pathwayTitle: '${degree.acronym} — Clarification Needed',
        components: const [
          'General Education (Core)',
          'Professional Education (Core)',
        ],
        needsClarification: true,
        clarificationNote:
            'Because your curriculum is not yet confirmed, we assigned General Education and Professional Education first without guessing a specialization.',
      );
    }

    // 3. Degree-specific pathways
    switch (degree) {
      case LetDegree.beed:
        if (curriculum == LetCurriculum.old &&
            (specialization == 'Early Childhood Education' ||
                specialization == 'Special Needs Education')) {
          return LetExamPathwayAssignment(
            pathwayId: 'beed_old_${_slug(specialization!)}',
            degree: LetDegree.beed,
            curriculum: LetCurriculum.old,
            displaySpecialization: specialization,
            level: LptLevel.elementary,
            educationCourse: 'BEED',
            majorForProfile: specialization,
            contentMajorTag: null,
            diagnosticSpecializationTag: null,
            pathwayTitle: 'LET Elementary — $specialization (Old Curriculum)',
            components: [
              'General Education',
              'Professional Education',
              'Specialization: $specialization',
            ],
            needsClarification: false,
            needsContentBankReview: true,
            contentReviewNote:
                'GenEd and ProfEd reviewers & drills are ready now. Dedicated $specialization specialization items are flagged for PRC content review.',
          );
        }
        final currSlug = (curriculum ?? LetCurriculum.current).storageCode;
        return LetExamPathwayAssignment(
          pathwayId: 'beed_${currSlug}_generalist',
          degree: LetDegree.beed,
          curriculum: curriculum ?? LetCurriculum.current,
          displaySpecialization: specialization == 'No Specialization / Other'
              ? 'No Specialization / Other'
              : null,
          level: LptLevel.elementary,
          educationCourse: 'BEED',
          majorForProfile: 'Generalist',
          contentMajorTag: null,
          diagnosticSpecializationTag: null,
          pathwayTitle: 'LET Elementary (Generalist)',
          components: const [
            'General Education (40%)',
            'Professional Education (60%)',
          ],
          needsClarification: false,
        );

      case LetDegree.beced:
        return const LetExamPathwayAssignment(
          pathwayId: 'beced_early_childhood',
          degree: LetDegree.beced,
          curriculum: null,
          displaySpecialization: 'Early Childhood Education',
          level: LptLevel.elementary,
          educationCourse: 'BECED',
          majorForProfile: 'Early Childhood Education',
          contentMajorTag: null,
          diagnosticSpecializationTag: null,
          pathwayTitle: 'LET BECEd — Early Childhood Education',
          components: [
            'General Education',
            'Professional Education',
            'BECEd Specialization: Early Childhood Education',
          ],
          needsClarification: false,
          needsContentBankReview: true,
          contentReviewNote:
              'Aligned with PRC Res. No. 2053(A), s. 2025. GenEd and ProfEd are active now; dedicated Early Childhood Education specialization items are flagged for content review.',
        );

      case LetDegree.bsned:
        return const LetExamPathwayAssignment(
          pathwayId: 'bsned_special_needs',
          degree: LetDegree.bsned,
          curriculum: null,
          displaySpecialization: 'Special Needs Education',
          level: LptLevel.elementary,
          educationCourse: 'BSNED',
          majorForProfile: 'Special Needs Education',
          contentMajorTag: null,
          diagnosticSpecializationTag: null,
          pathwayTitle: 'LET BSNEd — Special Needs Education',
          components: [
            'General Education',
            'Professional Education',
            'BSNEd Specialization: Special Needs Education',
          ],
          needsClarification: false,
          needsContentBankReview: true,
          contentReviewNote:
              'Aligned with PRC Res. No. 2053(A), s. 2025. GenEd and ProfEd are active now; dedicated Special Needs Education specialization items are flagged for content review.',
        );

      case LetDegree.bsed:
        final chosen = specialization?.trim() ?? '';
        final validOptions = specializationsFor(LetDegree.bsed, curriculum);
        if (chosen.isEmpty || !validOptions.contains(chosen)) {
          return LetExamPathwayAssignment(
            pathwayId: 'bsed_specialization_clarification',
            degree: LetDegree.bsed,
            curriculum: curriculum,
            displaySpecialization: null,
            level: LptLevel.elementary,
            educationCourse: 'BSED',
            majorForProfile: 'Pending Clarification',
            contentMajorTag: null,
            diagnosticSpecializationTag: null,
            pathwayTitle: 'BSEd — Specialization Not Selected',
            components: const [
              'General Education (Core)',
              'Professional Education (Core)',
            ],
            needsClarification: true,
            clarificationNote:
                'No default major was assigned. Select your BSEd major to unlock specialization drills.',
          );
        }
        final isOldMapeh = curriculum == LetCurriculum.old && chosen == 'MAPEH';
        final currSlug = (curriculum ?? LetCurriculum.current).storageCode;
        return LetExamPathwayAssignment(
          pathwayId: 'bsed_${currSlug}_${_slug(chosen)}',
          degree: LetDegree.bsed,
          curriculum: curriculum,
          displaySpecialization: chosen,
          level: LptLevel.secondary,
          educationCourse: 'BSED',
          majorForProfile: chosen,
          contentMajorTag: chosen,
          diagnosticSpecializationTag: chosen,
          pathwayTitle: isOldMapeh
              ? 'LET Secondary — MAPEH (Old Curriculum)'
              : 'LET Secondary — $chosen',
          components: [
            'General Education (20%)',
            'Professional Education (40%)',
            'Specialization: $chosen (40%)',
          ],
          needsClarification: false,
        );

      case LetDegree.bped:
        return const LetExamPathwayAssignment(
          pathwayId: 'bped_physical_education',
          degree: LetDegree.bped,
          curriculum: null,
          displaySpecialization: 'Physical Education',
          level: LptLevel.secondary,
          educationCourse: 'BPED',
          majorForProfile: 'Physical Education',
          contentMajorTag: 'MAPEH',
          diagnosticSpecializationTag: null,
          pathwayTitle: 'LET Secondary — Physical Education',
          components: [
            'General Education (20%)',
            'Professional Education (40%)',
            'Specialization: Physical Education (40%)',
          ],
          needsClarification: false,
          needsContentBankReview: true,
          contentReviewNote:
              'Diagnostic uses verified GenEd & ProfEd core while a dedicated BPEd-only specialization bank (separate from Music/Arts) is flagged for review.',
        );

      case LetDegree.bcaed:
        return const LetExamPathwayAssignment(
          pathwayId: 'bcaed_culture_and_arts',
          degree: LetDegree.bcaed,
          curriculum: null,
          displaySpecialization: 'Culture and Arts Education',
          level: LptLevel.secondary,
          educationCourse: 'BCAED',
          majorForProfile: 'Culture and Arts Education',
          contentMajorTag: 'MAPEH',
          diagnosticSpecializationTag: null,
          pathwayTitle: 'LET Secondary — Culture and Arts Education',
          components: [
            'General Education (20%)',
            'Professional Education (40%)',
            'Specialization: Culture and Arts Education (40%)',
          ],
          needsClarification: false,
          needsContentBankReview: true,
          contentReviewNote:
              'Diagnostic uses verified GenEd & ProfEd core while a dedicated BCAEd-only specialization bank (separate from PE/Health) is flagged for review.',
        );

      case LetDegree.btled:
        final chosen = specialization?.trim() ?? '';
        if (chosen.isEmpty || !btledSpecializations.contains(chosen)) {
          return LetExamPathwayAssignment(
            pathwayId: 'btled_specialization_clarification',
            degree: LetDegree.btled,
            curriculum: curriculum,
            displaySpecialization: null,
            level: LptLevel.elementary,
            educationCourse: 'BTLED',
            majorForProfile: 'Pending Clarification',
            contentMajorTag: null,
            diagnosticSpecializationTag: null,
            pathwayTitle: 'BTLEd — Specialization Not Selected',
            components: const [
              'General Education (Core)',
              'Professional Education (Core)',
            ],
            needsClarification: true,
            clarificationNote:
                'No default specialization was assigned. Select your BTLEd strand to unlock TLE specialization drills.',
          );
        }
        final isOld = curriculum == LetCurriculum.old;
        final currSlug = isOld ? 'old' : 'current';
        return LetExamPathwayAssignment(
          pathwayId: 'btled_${currSlug}_${_slug(chosen)}',
          degree: LetDegree.btled,
          curriculum: curriculum,
          displaySpecialization: chosen,
          level: LptLevel.secondary,
          educationCourse: 'BTLED',
          majorForProfile: chosen,
          contentMajorTag: 'TLE / TVTEd',
          diagnosticSpecializationTag: null,
          pathwayTitle: isOld
              ? 'LET Secondary — TLE (Old Curriculum)'
              : 'LET Secondary — BTLEd ($chosen)',
          components: [
            'General Education (20%)',
            'Professional Education (40%)',
            isOld
                ? 'Specialization: TLE — $chosen (40%)'
                : 'Specialization: $chosen (40%)',
          ],
          needsClarification: false,
          needsContentBankReview: true,
          contentReviewNote:
              'Diagnostic uses GenEd & ProfEd core so BTLEd ($chosen) is not mixed with BTVTEd items. Strand-specific BTLEd banks are flagged for educational validation.',
        );

      case LetDegree.btvted:
        return const LetExamPathwayAssignment(
          pathwayId: 'btvted_tvted',
          degree: LetDegree.btvted,
          curriculum: null,
          displaySpecialization: 'TVTEd',
          level: LptLevel.secondary,
          educationCourse: 'BTVTED',
          majorForProfile: 'TVTEd',
          contentMajorTag: 'TLE / TVTEd',
          diagnosticSpecializationTag: null,
          pathwayTitle: 'LET Secondary — TVTEd Pathway',
          components: [
            'General Education (20%)',
            'Professional Education (40%)',
            'Specialization: TVTEd (40%)',
          ],
          needsClarification: false,
          needsContentBankReview: true,
          contentReviewNote:
              'Diagnostic uses GenEd & ProfEd core so BTVTEd is not conflated with BTLEd items until dedicated TVTEd items are separated and validated.',
        );

      case LetDegree.otherNotSure:
        return const LetExamPathwayAssignment(
          pathwayId: 'other_clarification',
          degree: LetDegree.otherNotSure,
          curriculum: null,
          displaySpecialization: null,
          level: LptLevel.elementary,
          educationCourse: 'OTHER',
          majorForProfile: 'Pending Clarification',
          contentMajorTag: null,
          diagnosticSpecializationTag: null,
          pathwayTitle: 'Core LET Foundation (Clarification Needed)',
          components: [
            'General Education (Core)',
            'Professional Education (Core)',
          ],
          needsClarification: true,
        );
    }
  }
}
