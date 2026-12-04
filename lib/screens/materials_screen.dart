import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Guard to prevent stacking duplicate module reader sheets on rapid taps.
bool _isModuleReaderOpen = false;

/// Shared Reviewer Module Reader bottom sheet used by both Home Dashboard
/// (Continue Reviewing / Unfinished Module recommendations) and Study Materials.
Future<void> showStudyModuleReader({
  required BuildContext context,
  required BloomAppState appState,
  required StudyModule module,
  void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  })? onStartQuiz,
}) async {
  if (_isModuleReaderOpen) return;
  _isModuleReaderOpen = true;

  appState.markModuleOpened(module.id);
  final cs = Theme.of(context).colorScheme;
  final topicQs = appState.questionsForSubCategory(module.subCategory);
  final savedOffset = appState.moduleScrollOffsetFor(module.id);

  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _StudyModuleReaderSheet(
          appState: appState,
          moduleId: module.id,
          fallbackModule: module,
          topicQs: topicQs,
          initialScrollOffset: savedOffset,
          onStartQuiz: onStartQuiz,
        );
      },
    );
  } finally {
    _isModuleReaderOpen = false;
  }
}

class _StudyModuleReaderSheet extends StatefulWidget {
  const _StudyModuleReaderSheet({
    required this.appState,
    required this.moduleId,
    required this.fallbackModule,
    required this.topicQs,
    required this.initialScrollOffset,
    this.onStartQuiz,
  });

  final BloomAppState appState;
  final String moduleId;
  final StudyModule fallbackModule;
  final List<LptQuestion> topicQs;
  final double initialScrollOffset;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  })? onStartQuiz;

  @override
  State<_StudyModuleReaderSheet> createState() =>
      _StudyModuleReaderSheetState();
}

class _StudyModuleReaderSheetState extends State<_StudyModuleReaderSheet> {
  bool _restoredOffset = false;

  void _restoreScrollIfNeeded(ScrollController controller) {
    if (_restoredOffset || widget.initialScrollOffset <= 0) return;
    _restoredOffset = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;
      final maxExtent = controller.position.maxScrollExtent;
      final target = widget.initialScrollOffset.clamp(0.0, maxExtent);
      if (target > 0) {
        controller.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final module = widget.appState.moduleById(widget.moduleId) ??
            widget.fallbackModule;

        return DraggableScrollableSheet(
          initialChildSize: 0.82,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          expand: false,
          builder: (_, scrollController) {
            _restoreScrollIfNeeded(scrollController);
            return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollEndNotification &&
                    scrollController.hasClients) {
                  widget.appState.saveModuleScrollOffset(
                    module.id,
                    scrollController.offset,
                  );
                }
                return false;
              },
              child: Padding(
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
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            module.moduleLabel,
                            style: BloomTypography.labelMd(
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: module.isSaved
                              ? 'Remove from saved'
                              : 'Save for later',
                          onPressed: () {
                            widget.appState.toggleModuleSaved(module.id);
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
                    if (widget.topicQs.isNotEmpty) ...[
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
                              widget.topicQs.first.prompt,
                              style:
                                  BloomTypography.titleMd(color: cs.onSurface),
                            ),
                            const SizedBox(height: BloomSpacing.xs),
                            Text(
                              'Key Takeaway: ${widget.topicQs.first.rationale}',
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: BloomSpacing.xl),
                    if (widget.onStartQuiz != null &&
                        widget.topicQs.isNotEmpty) ...[
                      BloomPrimaryButton(
                        label:
                            'Practice ${module.subCategory} (${widget.topicQs.length} items)',
                        icon: Icons.quiz_outlined,
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onStartQuiz!(
                            quizKey: 'topic_${module.subCategory}',
                            title: '${module.subCategory} Practice',
                            subtitle: module.moduleLabel,
                            questions: widget.topicQs,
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
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  LptSubject? _selectedSubject;
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
    showStudyModuleReader(
      context: context,
      appState: widget.appState,
      module: module,
      onStartQuiz: widget.onStartQuiz,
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

    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return SingleChildScrollView(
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
                  streakDays: widget.appState.streakDays,
                  bestStreakDays: widget.appState.bestStreakDays,
                  studiedToday: widget.appState.studiedToday,
                  last7Days: widget.appState.last7DaysActivity,
                  hasPendingSync: widget.appState.hasPendingSync,
                  isPreviewMode: widget.appState.isPreviewMode,
                  onOpenProfile: widget.onOpenProfile,
                ),
                const SizedBox(height: BloomSpacing.lg),
                Text(
                  widget.appState.tr('Learn', 'Mag-aral'),
                  style: BloomTypography.headlineLg(color: headerFg),
                ),
                const SizedBox(height: BloomSpacing.xs),
                Text(
                  'Read short PRC reviewers, then practice directly from each lesson.',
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

            TextField(
              controller: _searchController,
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
              continueModule.isCompleted
                  ? 'All Reviewers Completed'
                  : (hasStartedReading
                      ? 'Continue Reviewing'
                      : 'Suggested First Lesson'),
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
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            continueModule.moduleLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BloomTypography.labelMd(
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.xs),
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
                    label: continueModule.isCompleted
                        ? 'Review Again'
                        : (hasStartedReading
                            ? 'Resume Reviewer'
                            : 'Start Reviewer'),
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
                Expanded(
                  child: Text(
                    'All Reviewers',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.titleLg(color: cs.onSurface),
                  ),
                ),
                const SizedBox(width: BloomSpacing.xs),
                Text(
                  '${filtered.length} shown',
                  style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: BloomSpacing.md),

            if (filtered.isEmpty)
              BloomCard(
                radius: BloomRadius.xl,
                child: Column(
                  children: [
                    Icon(
                      _savedOnly
                          ? Icons.bookmark_border
                          : Icons.menu_book_outlined,
                      size: 32,
                      color: cs.outline,
                    ),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      _savedOnly
                          ? 'No saved reviewers yet'
                          : 'No reviewers match your filter',
                      style: BloomTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _savedOnly
                          ? 'Tap the bookmark icon inside any reviewer to save it here.'
                          : 'Try clearing your search or switching subject filters.',
                      textAlign: TextAlign.center,
                      style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    BloomSecondaryButton(
                      label: 'Show All Reviewers',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _selectedSubject = null;
                          _savedOnly = false;
                          _searchQuery = '';
                        });
                      },
                    ),
                  ],
                ),
              ),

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
            ),
          ),
        ],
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
