import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Learn Tab (Study Materials Library) — implements the clear cycle:
/// Learn -> Practice -> Understand -> Review -> Master.
class StudyMaterialsScreen extends StatefulWidget {
  const StudyMaterialsScreen({
    super.key,
    required this.appState,
    required this.onOpenProfile,
    this.onStartQuiz,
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
  })? onStartQuiz;

  @override
  State<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends State<StudyMaterialsScreen> {
  String _searchQuery = '';
  LptSubject? _selectedSubject;
  bool _savedOnly = false;

  IconData _iconFor(String name) {
    switch (name) {
      case 'child_care':
        return Icons.child_care_outlined;
      case 'fact_check':
        return Icons.fact_check_outlined;
      case 'devices':
        return Icons.devices_outlined;
      case 'article':
        return Icons.article_outlined;
      case 'translate':
        return Icons.translate;
      case 'science':
        return Icons.science_outlined;
      case 'history_edu':
        return Icons.history_edu;
      case 'gavel':
        return Icons.gavel_outlined;
      case 'school':
        return Icons.school_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  void _openModuleReader(StudyModule module) {
    if (module.progress == 0) {
      widget.appState.updateModuleProgress(module.id, 0.35);
    }
    final cs = Theme.of(context).colorScheme;
    final topicQs = widget.appState.questionsForSubCategory(module.subCategory);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.82,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                BloomSpacing.xl,
                BloomSpacing.md,
                BloomSpacing.xl,
                BloomSpacing.xl,
              ),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: cs.outlineVariant,
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          module.moduleLabel,
                          style: BloomTypography.labelMd(
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Save for later',
                        onPressed: () {
                          widget.appState.toggleModuleSaved(module.id);
                          Navigator.pop(sheetContext);
                        },
                        icon: Icon(
                          module.isSaved
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: cs.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  Text(
                    module.title,
                    style: BloomTypography.headlineLg(color: cs.secondary),
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  Text(
                    module.summary,
                    style: BloomTypography.bodyLg(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.xl),
                  Text(
                    'Key Concepts & Definitions',
                    style: BloomTypography.titleLg(color: cs.onSurface),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  ...module.keyPoints.map(
                    (point) => Padding(
                      padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                      child: BloomCard(
                        padding: const EdgeInsets.all(BloomSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.local_florist,
                                size: 16,
                                color: cs.secondary,
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.md),
                            Expanded(
                              child: Text(
                                point,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (topicQs.isNotEmpty) ...[
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      'Example Board Application',
                      style: BloomTypography.titleLg(color: cs.onSurface),
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    BloomCard(
                      backgroundColor: cs.surfaceContainerLow,
                      padding: const EdgeInsets.all(BloomSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topicQs.first.prompt,
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          const SizedBox(height: BloomSpacing.xs),
                          Text(
                            'Key Takeaway: ${topicQs.first.rationale}',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: BloomSpacing.xl),
                  if (widget.onStartQuiz != null && topicQs.isNotEmpty) ...[
                    BloomPrimaryButton(
                      label: 'Practice ${module.subCategory} (${topicQs.length} items)',
                      icon: Icons.quiz_outlined,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        widget.onStartQuiz!(
                          quizKey: 'topic_${module.subCategory}',
                          title: '${module.subCategory} Practice',
                          subtitle: module.moduleLabel,
                          questions: topicQs,
                          mode: QuizMode.practice,
                          subject: module.subject,
                        );
                      },
                    ),
                    const SizedBox(height: BloomSpacing.md),
                  ],
                  BloomSecondaryButton(
                    label: module.isCompleted
                        ? 'Completed — Review Again'
                        : 'Mark Lesson Completed',
                    icon: Icons.check_circle_outline,
                    onPressed: () {
                      widget.appState.updateModuleProgress(module.id, 1.0);
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allModules = widget.appState.modules;
    final activeSubjects = widget.appState.activeSubjects;
    if (_selectedSubject != null && !activeSubjects.contains(_selectedSubject)) {
      _selectedSubject = null;
    }

    final continueModule = widget.appState.continueReadingModule;
    final hasStartedReading = continueModule.progress > 0;

    final savedCount = allModules.where((m) => m.isSaved).length;

    final filtered = allModules.where((m) {
      final matchesSaved = !_savedOnly || m.isSaved;
      final matchesSubject =
          _selectedSubject == null || m.subject == _selectedSubject;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          m.title.toLowerCase().contains(q) ||
          m.summary.toLowerCase().contains(q) ||
          m.subCategory.toLowerCase().contains(q);
      return matchesSaved && matchesSubject && matchesQuery;
    }).toList();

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
              streakDays: widget.appState.streakDays,
              bestStreakDays: widget.appState.bestStreakDays,
              studiedToday: widget.appState.studiedToday,
              last7Days: widget.appState.last7DaysActivity,
              hasPendingSync: widget.appState.hasPendingSync,
              isPreviewMode: widget.appState.isPreviewMode,
              onOpenProfile: widget.onOpenProfile,
            ),
            const SizedBox(height: BloomSpacing.xl),
            Text(
              widget.appState.tr('Learn', 'Mag-aral'),
              style: BloomTypography.headlineLg(color: cs.secondary),
            ),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Read short PRC reviewers, then practice directly from each lesson.',
              style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: BloomSpacing.lg),

            TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Search reviewers, theories, or laws...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: BloomSpacing.md),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All (${allModules.length})',
                    selected: _selectedSubject == null && !_savedOnly,
                    onTap: () => setState(() {
                      _selectedSubject = null;
                      _savedOnly = false;
                    }),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  _FilterChip(
                    label: 'Saved ($savedCount)',
                    selected: _savedOnly,
                    onTap: () => setState(() {
                      _savedOnly = !_savedOnly;
                      if (_savedOnly) _selectedSubject = null;
                    }),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  ...activeSubjects.map(
                    (subject) => Padding(
                      padding: const EdgeInsets.only(right: BloomSpacing.sm),
                      child: _FilterChip(
                        label: subject.shortLabel,
                        selected: _selectedSubject == subject && !_savedOnly,
                        onTap: () => setState(() {
                          _savedOnly = false;
                          _selectedSubject = subject;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text(
              hasStartedReading ? 'Continue Reviewing' : 'Suggested First Lesson',
              style: BloomTypography.titleLg(color: cs.onSurface),
            ),
            const SizedBox(height: BloomSpacing.md),

            BloomCard(
              radius: BloomRadius.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          continueModule.moduleLabel,
                          style: BloomTypography.labelMd(
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                      ),
                      Text(
                        '${(continueModule.progress * 100).round()}%',
                        style: BloomTypography.metricMd(color: cs.secondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Text(
                    continueModule.title,
                    style: BloomTypography.titleLg(color: cs.onSurface),
                  ),
                  const SizedBox(height: BloomSpacing.xs),
                  Text(
                    '${continueModule.readMinutes} min read • ${continueModule.summary}',
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  BloomProgressBar(value: continueModule.progress),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: hasStartedReading
                        ? 'Resume Reviewer'
                        : 'Start Reviewer',
                    icon: Icons.menu_book,
                    onPressed: () => _openModuleReader(continueModule),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Reviewers',
                  style: BloomTypography.titleLg(color: cs.onSurface),
                ),
                Text(
                  '${filtered.length} shown',
                  style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: BloomSpacing.md),

            ...filtered.map(
              (module) => Padding(
                padding: const EdgeInsets.only(bottom: BloomSpacing.md),
                child: BloomCard(
                  onTap: () => _openModuleReader(module),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: module.isCompleted
                              ? BloomColors.successContainer
                              : cs.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: Icon(
                          module.isCompleted
                              ? Icons.check_circle_outline
                              : _iconFor(module.iconName),
                          size: 20,
                          color: module.isCompleted
                              ? BloomColors.onSuccessContainer
                              : cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              module.title,
                              style: BloomTypography.titleMd(
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${module.moduleLabel} • ${module.pages} pages • ${module.statusLabel}',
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? cs.secondary : cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected ? cs.secondary : cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected ? cs.onSecondary : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
