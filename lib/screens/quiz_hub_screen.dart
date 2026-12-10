import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Practice Tab — clean progressive disclosure for 3 distinct modes:
/// 1. Practice Mode (untimed, immediate explanations)
/// 2. Timed Drill (configurable timer, review after submit)
/// 3. Mock Examination (PRC subject distribution, configurable timing)
class QuizHubScreen extends StatefulWidget {
  const QuizHubScreen({
    super.key,
    required this.appState,
    required this.onOpenProfile,
    required this.onStartQuiz,
    this.requestedMode,
    this.requestToken = 0,
  });

  final BloomAppState appState;
  final VoidCallback onOpenProfile;
  final QuizMode? requestedMode;
  final int requestToken;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
    int? customDurationSeconds,
  }) onStartQuiz;

  @override
  State<QuizHubScreen> createState() => _QuizHubScreenState();
}

class _QuizHubScreenState extends State<QuizHubScreen> {
  late QuizMode _selectedMode = widget.requestedMode ?? QuizMode.practice;
  int _selectedItemCount = 10; // 5, 10, 15, or 0 (All)
  late int _timedMinutes =
      widget.requestedMode == QuizMode.mockExam ? 60 : 10;

  @override
  void didUpdateWidget(covariant QuizHubScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.requestToken != oldWidget.requestToken &&
        widget.requestedMode != null) {
      setState(() {
        _selectedMode = widget.requestedMode!;
        if (_selectedMode == QuizMode.mockExam) {
          _timedMinutes = 60;
        }
      });
    }
  }

  List<LptQuestion> _pickQuestions(
    List<LptQuestion> source, {
    bool shuffle = true,
  }) {
    final targetCount = _selectedItemCount == 0 || source.length <= _selectedItemCount
        ? source.length
        : _selectedItemCount;
    if (!shuffle) {
      return source.take(targetCount).toList();
    }
    return widget.appState.buildAdaptiveDrillFromPool(
      source,
      count: targetCount,
    );
  }

  /// Computes the exact PRC-weighted Mock Examination breakdown supported by
  /// the available question bank (capped at a standard 150-item PRC session).
  ({int totalItems, Map<LptSubject, int> breakdown, bool isFullLength})
      _mockExamSpec(BloomAppState appState) {
    final subjects = appState.activeSubjects;
    double maxBalancedTotal = double.infinity;

    for (final subject in subjects) {
      final count = appState.questionsForSubject(subject).length;
      final weight = appState.level.weightFor(subject);
      if (weight > 0) {
        final possible = count / weight;
        if (possible < maxBalancedTotal) {
          maxBalancedTotal = possible;
        }
      }
    }

    final balancedCap = maxBalancedTotal.isFinite
        ? maxBalancedTotal.floor().clamp(0, 150)
        : 0;

    final breakdown = <LptSubject, int>{};
    var total = 0;
    for (final subject in subjects) {
      final available = appState.questionsForSubject(subject).length;
      if (available == 0) continue;
      final target = balancedCap > 0
          ? (balancedCap * appState.level.weightFor(subject))
              .round()
              .clamp(1, available)
          : available;
      breakdown[subject] = target;
      total += target;
    }

    return (
      totalItems: total,
      breakdown: breakdown,
      isFullLength: total >= 150,
    );
  }

  /// Builds a deduplicated PRC-weighted Mock Examination pool enforcing exact
  /// Elementary (40% GenEd / 60% ProfEd) or Secondary (20% GenEd / 40% ProfEd /
  /// 40% Specialization) proportions.
  List<LptQuestion> _buildMockExamPool() {
    final appState = widget.appState;
    final spec = _mockExamSpec(appState);
    final rng = Random();
    final pool = <LptQuestion>[];
    final seenIds = <String>{};

    for (final entry in spec.breakdown.entries) {
      final qs = List<LptQuestion>.from(appState.questionsForSubject(entry.key))
        ..shuffle(rng);
      var added = 0;
      for (final q in qs) {
        if (added >= entry.value) break;
        if (seenIds.add(q.id)) {
          pool.add(q);
          added++;
        }
      }
    }
    return pool;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final appState = widget.appState;
    final durationSecs = _selectedMode.isTimed ? _timedMinutes * 60 : null;
    final mockSpec = _mockExamSpec(appState);
    final mockBreakdownText = mockSpec.breakdown.entries
        .map((e) => '${e.value} ${e.key.shortLabel}')
        .join(' • ');

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return RefreshIndicator(
      color: BloomColors.secondary,
      backgroundColor: BloomColors.primary,
      onRefresh: appState.pullToRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: BloomSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BloomLivelyHeader(
            topPadding: BloomSpacing.md,
            bottomPadding: BloomSpacing.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloomTopHeader(
                  streakDays: appState.streakDays,
                  bestStreakDays: appState.bestStreakDays,
                  studiedToday: appState.studiedToday,
                  last7Days: appState.last7DaysActivity,
                  hasPendingSync: appState.hasPendingSync,
                  isPreviewMode: appState.isPreviewMode,
                  onOpenProfile: widget.onOpenProfile,
                ),
                const SizedBox(height: BloomSpacing.lg),
                Text(
                  appState.tr('Practice', 'Pagsasanay'),
                  style: BloomTypography.headlineLg(color: headerFg),
                ),
                const SizedBox(height: BloomSpacing.xs),
                Text(
                  'Choose a mode, study at your own pace, and retake any quiz as often as you need.',
                  style: BloomTypography.bodyMd(color: headerSubFg),
                ),
              ],
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BloomSpacing.pageMargin,
                  BloomSpacing.md,
                  BloomSpacing.pageMargin,
                  0,
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

            // Mode Selector (Practice / Timed Drill / Mock Exam)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: QuizMode.values.map((mode) {
                  final selected = _selectedMode == mode;
                  return Padding(
                    padding: const EdgeInsets.only(right: BloomSpacing.sm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      onTap: () => setState(() {
                        _selectedMode = mode;
                        if (mode == QuizMode.mockExam) {
                          _timedMinutes = 30;
                        } else if (mode == QuizMode.timedDrill) {
                          _timedMinutes = 10;
                        }
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? cs.secondary
                              : cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                          border: Border.all(
                            color: selected ? cs.secondary : cs.outlineVariant,
                          ),
                        ),
                        child: Text(
                          mode.label,
                          style: BloomTypography.labelMd(
                            color: selected
                                ? cs.onSecondary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: BloomSpacing.md),

            // Progressive disclosure: show only controls relevant to the selected mode
            if (_selectedMode != QuizMode.mockExam) ...[
              Row(
                children: [
                  Text(
                    'Items:',
                    style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final count in [5, 10, 15, 30, 0])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _SmallChip(
                                label: count == 0 ? 'All' : '$count',
                                selected: _selectedItemCount == count,
                                onTap: () =>
                                    setState(() => _selectedItemCount = count),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (_selectedMode.isTimed) ...[
              const SizedBox(height: BloomSpacing.sm),
              Row(
                children: [
                  Text(
                    'Timer:',
                    style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final mins in _selectedMode == QuizMode.mockExam
                              ? [20, 30, 60, 90]
                              : [5, 10, 15, 20])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _SmallChip(
                                label: '$mins min',
                                selected: _timedMinutes == mins,
                                onTap: () =>
                                    setState(() => _timedMinutes = mins),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: BloomSpacing.lg),

            // Primary Mode Launch Card
            BloomCard(
              radius: BloomRadius.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedMode == QuizMode.practice
                        ? 'Mixed Practice Session'
                        : (_selectedMode == QuizMode.timedDrill
                            ? 'Timed Mixed Drill ($_timedMinutes min)'
                            : 'PRC Mock Examination ($_timedMinutes min)'),
                    style: BloomTypography.titleLg(color: cs.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedMode == QuizMode.practice
                        ? 'Untimed with immediate answer explanations. Ideal for learning.'
                        : (_selectedMode == QuizMode.timedDrill
                            ? 'Clear countdown timer with answers reviewed after submission.'
                            : '${mockSpec.totalItems}-item PRC-weighted (${appState.level.weightSummary}) simulation ($mockBreakdownText)${mockSpec.isFullLength ? '' : ' — scaled to current available bank'}.'),
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: _selectedMode == QuizMode.mockExam
                        ? 'Start Mock Examination'
                        : 'Start ${_selectedMode.label}',
                    icon: Icons.play_arrow,
                    onPressed: _selectedMode == QuizMode.mockExam &&
                            mockSpec.totalItems == 0
                        ? null
                        : () {
                      if (_selectedMode == QuizMode.mockExam) {
                        final mockPool = _buildMockExamPool();
                        if (mockPool.isEmpty) return;
                        widget.onStartQuiz(
                          quizKey: 'mock_${appState.level.name}_${appState.major}',
                          title: 'Mock Examination',
                          subtitle: '${appState.level.label} • ${mockPool.length} items',
                          questions: mockPool,
                          mode: QuizMode.mockExam,
                          customDurationSeconds: durationSecs,
                        );
                      } else {
                        final picked = _pickQuestions(appState.allQuestions);
                        widget.onStartQuiz(
                          quizKey: 'mixed_${_selectedMode.name}',
                          title: _selectedMode == QuizMode.timedDrill
                              ? 'Timed ${picked.length}-Item Drill'
                              : '${picked.length}-Item Practice',
                          subtitle: appState.level.label,
                          questions: picked,
                          mode: _selectedMode,
                          customDurationSeconds: durationSecs,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text(
              'Practice by Subject',
              style: BloomTypography.headlineMd(color: cs.onSurface),
            ),
            const SizedBox(height: BloomSpacing.md),

            ...appState.activeSubjects.map((subject) {
              final qs = appState.questionsForSubject(subject);
              final mastery = appState.masteryFor(subject);
              final weightPct =
                  (appState.level.weightFor(subject) * 100).round();
              final displayTitle = subject == LptSubject.specialization
                  ? 'Major: ${appState.major}'
                  : subject.fullLabel;
              final quizKey =
                  'subject_${subject.name}_${subject == LptSubject.specialization ? appState.major : 'core'}';
              final stats = appState.attemptStatsFor(quizKey);

              return Padding(
                padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                child: BloomCard(
                  onTap: qs.isEmpty
                      ? null
                      : () => widget.onStartQuiz(
                            quizKey: quizKey,
                            title: '$displayTitle Quiz',
                            subtitle: subject.shortLabel,
                            questions: _selectedMode == QuizMode.mockExam
                                ? qs
                                : _pickQuestions(qs, shuffle: false),
                            mode: _selectedMode == QuizMode.mockExam
                                ? QuizMode.practice
                                : _selectedMode,
                            subject: subject,
                            customDurationSeconds:
                                _selectedMode == QuizMode.timedDrill
                                    ? durationSecs
                                    : null,
                          ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: BloomColors.primary,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: const Icon(
                          Icons.quiz_outlined,
                          color: BloomColors.onPrimary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayTitle,
                              style:
                                  BloomTypography.titleMd(color: cs.onSurface),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              stats != null
                                  ? '${qs.length} items • Best ${stats.bestScore}% (${stats.attemptCount} ${stats.attemptCount == 1 ? 'try' : 'tries'})'
                                  : '${qs.length} items • Weight $weightPct% • ${mastery == null ? 'Not started' : '$mastery%'}',
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: BloomSpacing.lg),

            // Build Your Own Drill Card
            BloomCard(
              onTap: () => _openCustomDrillBuilder(context, durationSecs),
              padding: const EdgeInsets.all(BloomSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      color: cs.onPrimaryContainer,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: BloomSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.tr(
                            'Build Your Own Drill',
                            'Gumawa ng Sariling Drill',
                          ),
                          style: BloomTypography.titleMd(color: cs.onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.tr(
                            'Mix Subject, Unseen/Missed/Saved, Difficulty & Length',
                            'Pumili ng Subject, Status, Antas ng Hirap, at Bilang ng Tanong',
                          ),
                          style: BloomTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ).copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.lg),
            Text(
              'Drill by PRC Subject Area (TOS)',
              style: BloomTypography.headlineMd(color: cs.onSurface),
            ),
            const SizedBox(height: BloomSpacing.md),

            Wrap(
              spacing: BloomSpacing.sm,
              runSpacing: BloomSpacing.sm,
              children: appState.subCategoriesFor(null).map((subCat) {
                final topicQs = appState.questionsForSubCategory(subCat);
                return InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  onTap: topicQs.isEmpty
                      ? null
                      : () => widget.onStartQuiz(
                            quizKey: 'topic_$subCat',
                            title: '$subCat Practice',
                            subtitle: 'PRC TOS Competency',
                            questions: topicQs,
                            mode: _selectedMode == QuizMode.mockExam
                                ? QuizMode.practice
                                : _selectedMode,
                            subject: topicQs.first.subject,
                            customDurationSeconds:
                                _selectedMode == QuizMode.timedDrill
                                    ? durationSecs
                                    : null,
                          ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(BloomRadius.md),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            subCat,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BloomTypography.labelMd(color: cs.secondary),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            '${topicQs.length}',
                            style: BloomTypography.metricMd(
                              color: cs.onPrimaryContainer,
                            ).copyWith(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  const _SmallChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? cs.primaryContainer : cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected ? BloomColors.primary : cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

extension _CustomDrillBuilderExt on _QuizHubScreenState {
  void _openCustomDrillBuilder(BuildContext context, int? durationSecs) {
    final cs = Theme.of(context).colorScheme;
    final appState = widget.appState;
    LptSubject? selectedSubject;
    var statusFilter = 'all';
    QuestionDifficulty? selectedDifficulty;
    int? selectedLimit = 10;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final matchingAll = appState.buildCustomDrill(
              subject: selectedSubject,
              statusFilter: statusFilter,
              difficulty: selectedDifficulty,
            );
            final totalAvailable = matchingAll.length;
            final actualCount = selectedLimit == null
                ? totalAvailable
                : (totalAvailable < selectedLimit!
                    ? totalAvailable
                    : selectedLimit!);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BloomSpacing.xl,
                  BloomSpacing.md,
                  BloomSpacing.xl,
                  BloomSpacing.xl,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: cs.outlineVariant,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                      Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: cs.secondary,
                          ),
                          const SizedBox(width: BloomSpacing.xs),
                          Expanded(
                            child: Text(
                              appState.tr(
                                'Build Your Own Drill',
                                'Gumawa ng Sariling Drill',
                              ),
                              style: BloomTypography.headlineMd(
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: totalAvailable > 0
                                  ? cs.primaryContainer
                                  : cs.surfaceContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              '$totalAvailable found',
                              style: BloomTypography.labelSm(
                                color: totalAvailable > 0
                                    ? cs.onPrimaryContainer
                                    : cs.onSurfaceVariant,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Text(
                        'Subject',
                        style: BloomTypography.labelMd(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                      Wrap(
                        spacing: BloomSpacing.xs,
                        runSpacing: BloomSpacing.xs,
                        children: [
                          _SmallChip(
                            label: 'All Subjects',
                            selected: selectedSubject == null,
                            onTap: () =>
                                setSheetState(() => selectedSubject = null),
                          ),
                          ...appState.level.activeSubjects.map(
                            (subj) => _SmallChip(
                              label: subj == LptSubject.specialization
                                  ? appState.major
                                  : subj.shortLabel,
                              selected: selectedSubject == subj,
                              onTap: () =>
                                  setSheetState(() => selectedSubject = subj),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Text(
                        'Question Status',
                        style: BloomTypography.labelMd(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                      Wrap(
                        spacing: BloomSpacing.xs,
                        runSpacing: BloomSpacing.xs,
                        children: [
                          _SmallChip(
                            label: 'All',
                            selected: statusFilter == 'all',
                            onTap: () =>
                                setSheetState(() => statusFilter = 'all'),
                          ),
                          _SmallChip(
                            label: 'Unseen',
                            selected: statusFilter == 'unseen',
                            onTap: () =>
                                setSheetState(() => statusFilter = 'unseen'),
                          ),
                          _SmallChip(
                            label: 'Missed',
                            selected: statusFilter == 'missed',
                            onTap: () =>
                                setSheetState(() => statusFilter = 'missed'),
                          ),
                          _SmallChip(
                            label: 'Saved',
                            selected: statusFilter == 'bookmarked',
                            onTap: () => setSheetState(
                              () => statusFilter = 'bookmarked',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Text(
                        'Difficulty',
                        style: BloomTypography.labelMd(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                      Wrap(
                        spacing: BloomSpacing.xs,
                        runSpacing: BloomSpacing.xs,
                        children: [
                          _SmallChip(
                            label: 'Any',
                            selected: selectedDifficulty == null,
                            onTap: () =>
                                setSheetState(() => selectedDifficulty = null),
                          ),
                          _SmallChip(
                            label: 'Easy',
                            selected:
                                selectedDifficulty == QuestionDifficulty.easy,
                            onTap: () => setSheetState(
                              () =>
                                  selectedDifficulty = QuestionDifficulty.easy,
                            ),
                          ),
                          _SmallChip(
                            label: 'Moderate',
                            selected: selectedDifficulty ==
                                QuestionDifficulty.moderate,
                            onTap: () => setSheetState(
                              () => selectedDifficulty =
                                  QuestionDifficulty.moderate,
                            ),
                          ),
                          _SmallChip(
                            label: 'HOTS (Difficult)',
                            selected: selectedDifficulty ==
                                QuestionDifficulty.difficult,
                            onTap: () => setSheetState(
                              () => selectedDifficulty =
                                  QuestionDifficulty.difficult,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      Text(
                        'Drill Length',
                        style: BloomTypography.labelMd(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.xs),
                      Wrap(
                        spacing: BloomSpacing.xs,
                        runSpacing: BloomSpacing.xs,
                        children: [5, 10, 15, 25, null].map((len) {
                          return _SmallChip(
                            label: len == null ? 'All' : '$len items',
                            selected: selectedLimit == len,
                            onTap: () =>
                                setSheetState(() => selectedLimit = len),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: BloomSpacing.lg),
                      BloomPrimaryButton(
                        label: totalAvailable == 0
                            ? 'No Matching Questions'
                            : 'Start Custom Drill ($actualCount ${actualCount == 1 ? 'item' : 'items'})',
                        icon: Icons.play_arrow_rounded,
                        onPressed: totalAvailable == 0
                            ? null
                            : () {
                                final pool = appState.buildCustomDrill(
                                  subject: selectedSubject,
                                  statusFilter: statusFilter,
                                  difficulty: selectedDifficulty,
                                  limit: selectedLimit,
                                );
                                Navigator.of(sheetContext).pop();
                                final mode = _selectedMode == QuizMode.mockExam
                                    ? QuizMode.practice
                                    : _selectedMode;
                                widget.onStartQuiz(
                                  quizKey:
                                      'custom_${selectedSubject?.name ?? 'all'}_${statusFilter}_${selectedDifficulty?.name ?? 'any'}',
                                  title: 'Custom Drill',
                                  subtitle:
                                      '${selectedSubject?.shortLabel ?? 'All Subjects'} • ${statusFilter.toUpperCase()}',
                                  questions: pool,
                                  mode: mode,
                                  subject: selectedSubject,
                                  customDurationSeconds:
                                      mode == QuizMode.timedDrill
                                          ? durationSecs
                                          : null,
                                );
                              },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
