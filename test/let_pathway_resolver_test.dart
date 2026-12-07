import 'package:bloom_lpt/models/bloom_models.dart';
import 'package:bloom_lpt/screens/onboarding_screen.dart';
import 'package:bloom_lpt/services/let_pathway_resolver.dart';
import 'package:bloom_lpt/state/bloom_app_state.dart';
import 'package:bloom_lpt/theme/bloom_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('LetPathwayResolver — PRC Res. 2053(A), s. 2025 conditional rules', () {
    test('Step 1 exposes exact 9 degrees with acronym + full name', () {
      expect(LetDegree.values.length, 9);
      expect(
        LetDegree.values.map((d) => d.acronym).toList(),
        [
          'BEEd',
          'BECEd',
          'BSNEd',
          'BSEd',
          'BPEd',
          'BCAEd',
          'BTLEd',
          'BTVTEd',
          'Other / Not Sure',
        ],
      );
      for (final d in LetDegree.values) {
        expect(d.fullName.trim().isNotEmpty, isTrue);
      }
    });

    test('Step 2 (Curriculum) is ONLY shown for BEEd, BSEd, and BTLEd', () {
      expect(LetPathwayResolver.needsCurriculumStep(LetDegree.beed), isTrue);
      expect(LetPathwayResolver.needsCurriculumStep(LetDegree.bsed), isTrue);
      expect(LetPathwayResolver.needsCurriculumStep(LetDegree.btled), isTrue);

      for (final skipped in [
        LetDegree.beced,
        LetDegree.bsned,
        LetDegree.bped,
        LetDegree.bcaed,
        LetDegree.btvted,
        LetDegree.otherNotSure,
      ]) {
        expect(LetPathwayResolver.needsCurriculumStep(skipped), isFalse);
        expect(
          LetPathwayResolver.needsSpecializationStep(skipped, null),
          isFalse,
        );
      }
    });

    test('BSEd distinguishes Current (7 majors) vs Old Curriculum (8 incl. MAPEH)', () {
      final current =
          LetPathwayResolver.specializationsFor(LetDegree.bsed, LetCurriculum.current);
      final old =
          LetPathwayResolver.specializationsFor(LetDegree.bsed, LetCurriculum.old);

      expect(current.contains('MAPEH'), isFalse);
      expect(current.length, 7);
      expect(old.contains('MAPEH'), isTrue);
      expect(old.length, 8);

      final mapehOld = LetPathwayResolver.resolve(
        degree: LetDegree.bsed,
        curriculum: LetCurriculum.old,
        specialization: 'MAPEH',
      );
      expect(mapehOld.level, LptLevel.secondary);
      expect(mapehOld.contentMajorTag, 'MAPEH');
      expect(mapehOld.needsClarification, isFalse);
    });

    test('BEEd Current skips Step 3; Old shows exact 3 options; Not Sure flags clarification', () {
      expect(
        LetPathwayResolver.needsSpecializationStep(
          LetDegree.beed,
          LetCurriculum.current,
        ),
        isFalse,
      );
      expect(
        LetPathwayResolver.specializationsFor(LetDegree.beed, LetCurriculum.old),
        [
          'Early Childhood Education',
          'Special Needs Education',
          'No Specialization / Other',
        ],
      );

      final beedCurrent = LetPathwayResolver.resolve(
        degree: LetDegree.beed,
        curriculum: LetCurriculum.current,
      );
      expect(beedCurrent.level, LptLevel.elementary);
      expect(beedCurrent.contentMajorTag, isNull);
      expect(beedCurrent.needsClarification, isFalse);

      final beedOldEce = LetPathwayResolver.resolve(
        degree: LetDegree.beed,
        curriculum: LetCurriculum.old,
        specialization: 'Early Childhood Education',
      );
      expect(beedOldEce.displaySpecialization, 'Early Childhood Education');
      expect(beedOldEce.needsContentBankReview, isTrue);
      expect(beedOldEce.contentMajorTag, isNull);
    });

    test('BTLEd shows exact 4 strands and distinguishes Current vs Old', () {
      final strands = LetPathwayResolver.specializationsFor(
        LetDegree.btled,
        LetCurriculum.current,
      );
      expect(strands, [
        'Agriculture and Fishery Arts',
        'Home Economics',
        'Information and Communication Technology',
        'Industrial Arts',
      ]);

      final btledCur = LetPathwayResolver.resolve(
        degree: LetDegree.btled,
        curriculum: LetCurriculum.current,
        specialization: 'Home Economics',
      );
      final btledOld = LetPathwayResolver.resolve(
        degree: LetDegree.btled,
        curriculum: LetCurriculum.old,
        specialization: 'Home Economics',
      );
      expect(btledCur.contentMajorTag, 'TLE / TVTEd');
      expect(btledOld.pathwayTitle.contains('Old Curriculum'), isTrue);
    });

    test('BECEd, BSNEd, BPEd, BCAEd, BTVTEd use degree-specific pathways directly', () {
      final beced = LetPathwayResolver.resolve(degree: LetDegree.beced);
      final bsned = LetPathwayResolver.resolve(degree: LetDegree.bsned);
      final bped = LetPathwayResolver.resolve(degree: LetDegree.bped);
      final bcaed = LetPathwayResolver.resolve(degree: LetDegree.bcaed);
      final btvted = LetPathwayResolver.resolve(degree: LetDegree.btvted);

      expect(beced.displaySpecialization, 'Early Childhood Education');
      expect(bsned.displaySpecialization, 'Special Needs Education');
      expect(bped.displaySpecialization, 'Physical Education');
      expect(bcaed.displaySpecialization, 'Culture and Arts Education');
      expect(btvted.displaySpecialization, 'TVTEd');
      expect(btvted.contentMajorTag, 'TLE / TVTEd');
    });

    test('Not Sure / Other NEVER defaults to English and flags clarification', () {
      for (final res in [
        LetPathwayResolver.resolve(degree: LetDegree.otherNotSure),
        LetPathwayResolver.resolve(
          degree: LetDegree.beed,
          curriculum: LetCurriculum.notSure,
        ),
        LetPathwayResolver.resolve(
          degree: LetDegree.bsed,
          curriculum: LetCurriculum.notSure,
        ),
        LetPathwayResolver.resolve(
          degree: LetDegree.btled,
          curriculum: LetCurriculum.notSure,
        ),
      ]) {
        expect(res.needsClarification, isTrue);
        expect(res.contentMajorTag, isNull);
        expect(res.majorForProfile, isNot('English'));
      }
    });
  });

  testWidgets('Onboarding Stage 2 guided flow: BSEd -> Old -> MAPEH -> Summary -> Warm-Up Intro',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = BloomAppState();
    await state.loadFromStorage();
    await state.saveOnboardingCheckpoint(stage: 2, learnerName: 'Teacher Ana');

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBloomTheme(),
        home: OnboardingScreen(appState: state, onCompleted: () {}),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: Select BSEd (acronym + full degree name visible)
    expect(find.text('BSEd'), findsOneWidget);
    expect(find.text('Bachelor of Secondary Education'), findsOneWidget);
    await tester.tap(find.text('BSEd'));
    await tester.pumpAndSettle();

    // Step 2: Curriculum question appears
    expect(find.text('Which curriculum did you graduate under?'), findsOneWidget);
    await tester.tap(find.text('Old Curriculum'));
    await tester.pumpAndSettle();

    // Step 3: MAPEH is available under BSEd Old Curriculum
    expect(find.text('Select your Major / Specialization'), findsOneWidget);
    await tester.ensureVisible(find.text('MAPEH'));
    await tester.tap(find.text('MAPEH'));
    await tester.pumpAndSettle();

    // Step 4: Summary with Edit & Confirm
    expect(find.text('Confirm your LET pathway'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // Advances smoothly into existing Stage 3: Diagnostic Assessment Intro
    expect(find.text("Let's discover what you already know!"), findsOneWidget);
    expect(state.educationCourse, 'BSED');
    expect(state.curriculumCode, 'old');
    expect(state.major, 'MAPEH');
    expect(state.contentMajorTag, 'MAPEH');
    state.dispose();
  });
}
