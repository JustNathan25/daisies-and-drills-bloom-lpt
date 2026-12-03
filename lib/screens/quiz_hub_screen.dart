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
  });

  final BloomAppState appState;
  final VoidCallback onOpenProfile;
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
  QuizMode _selectedMode = QuizMode.practice;
  int _selectedItemCount = 10; // 5, 10, 15, or 0 (All)
  int _timedMinutes = 10; // Configurable timer for Timed Drill / Mock Exam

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

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          BloomSpacing.pageMargin,
          BloomSpacing.lg,
          BloomSpacing.pageMargin,
          BloomSpacing.section,
        ),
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
            const SizedBox(height: BloomSpacing.xl),
            Text(
              appState.tr('Practice', 'Pagsasanay'),
              style: BloomTypography.headlineLg(color: cs.secondary),
            ),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Choose a mode, study at your own pace, and retake any quiz as often as you need.',
              style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: BloomSpacing.lg),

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
