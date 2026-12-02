import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Screen 3 from Google Stitch: Study Materials Library
class StudyMaterialsScreen extends StatefulWidget {
  const StudyMaterialsScreen({
    super.key,
    required this.appState,
  });

  final BloomAppState appState;

  @override
  State<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends State<StudyMaterialsScreen> {
  String _searchQuery = '';
  LptSubject? _selectedSubject; // null == All

  IconData _iconFor(String name) {
    switch (name) {
      case 'check_circle':
        return Icons.check_circle_outline;
      case 'fact_check':
        return Icons.fact_check_outlined;
      case 'article':
        return Icons.article_outlined;
      case 'history_edu':
        return Icons.history_edu;
      case 'gavel':
        return Icons.gavel_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  void _openModuleReader(StudyModule module) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BloomColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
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
                        color: BloomColors.outlineVariant,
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
                          color: BloomColors.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          module.moduleLabel,
                          style: BloomTypography.labelMd(
                            color: BloomColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          widget.appState.toggleModuleSaved(module.id);
                          Navigator.pop(sheetContext);
                        },
                        icon: Icon(
                          module.isSaved
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: BloomColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.sm),
                  Text(module.title, style: BloomTypography.headlineLg()),
                  const SizedBox(height: BloomSpacing.sm),
                  Text(module.summary, style: BloomTypography.bodyLg()),
                  const SizedBox(height: BloomSpacing.xl),
                  Text(
                    'High-Yield Key Notes',
                    style: BloomTypography.titleLg(),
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
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.local_florist,
                                size: 16,
                                color: BloomColors.secondary,
                              ),
                            ),
                            const SizedBox(width: BloomSpacing.md),
                            Expanded(
                              child: Text(
                                point,
                                style: BloomTypography.bodyMd(
                                  color: BloomColors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: module.isCompleted
                        ? 'Completed — Review Again'
                        : 'Mark Module Completed',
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
    final allModules = widget.appState.modules;
    final continueModule = widget.appState.continueReadingModule;

    final filtered = allModules.where((m) {
      final matchesSubject =
          _selectedSubject == null || m.subject == _selectedSubject;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          m.title.toLowerCase().contains(q) ||
          m.summary.toLowerCase().contains(q) ||
          m.subject.shortLabel.toLowerCase().contains(q);
      return matchesSubject && matchesQuery;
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
            BloomTopHeader(streakDays: widget.appState.streakDays),
            const SizedBox(height: BloomSpacing.xl),
            Text('Study Materials', style: BloomTypography.headlineLg()),
            const SizedBox(height: BloomSpacing.xs),
            Text(
              'Structured LPT reviewers for ProfEd, GenEd, and Specialization.',
              style: BloomTypography.bodyMd(),
            ),
            const SizedBox(height: BloomSpacing.lg),

            // Search bar
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Search reviewers, topics, or theories...',
                prefixIcon: Icon(
                  Icons.search,
                  color: BloomColors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: BloomSpacing.md),

            // Category filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All (${allModules.length})',
                    selected: _selectedSubject == null,
                    onTap: () => setState(() => _selectedSubject = null),
                  ),
                  const SizedBox(width: BloomSpacing.sm),
                  ...LptSubject.values.map(
                    (subject) => Padding(
                      padding: const EdgeInsets.only(right: BloomSpacing.sm),
                      child: _FilterChip(
                        label: subject.shortLabel,
                        selected: _selectedSubject == subject,
                        onTap: () => setState(() => _selectedSubject = subject),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: BloomSpacing.xl),
            Text('Continue Reading', style: BloomTypography.titleLg()),
            const SizedBox(height: BloomSpacing.md),

            // Continue Reading featured card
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
                          color: BloomColors.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Text(
                          continueModule.moduleLabel,
                          style: BloomTypography.labelMd(
                            color: BloomColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                      Text(
                        '${(continueModule.progress * 100).round()}%',
                        style: BloomTypography.metricMd(
                          color: BloomColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  Text(continueModule.title, style: BloomTypography.titleLg()),
                  const SizedBox(height: BloomSpacing.xs),
                  Text(
                    '${continueModule.readMinutes} min read left • ${continueModule.summary}',
                    style: BloomTypography.bodyMd(),
                  ),
                  const SizedBox(height: BloomSpacing.md),
                  BloomProgressBar(value: continueModule.progress),
                  const SizedBox(height: BloomSpacing.lg),
                  BloomPrimaryButton(
                    label: 'Resume Reviewer',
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
                Text('All Modules', style: BloomTypography.titleLg()),
                Text(
                  '${filtered.length} shown',
                  style: BloomTypography.labelMd(),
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
                              : BloomColors.primaryContainer,
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                        ),
                        child: Icon(
                          _iconFor(module.iconName),
                          size: 20,
                          color: module.isCompleted
                              ? BloomColors.onSuccessContainer
                              : BloomColors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: BloomSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              module.title,
                              style: BloomTypography.titleMd(),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${module.subject.shortLabel} • ${module.pages} pages • ${module.statusLabel}',
                              style: BloomTypography.bodyMd()
                                  .copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: BloomColors.onSurfaceVariant,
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
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      onTap: onTap,
      child: AnimatedContainer(
        duration: BloomMotion.stateChange,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? BloomColors.secondary
              : BloomColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected
                ? BloomColors.secondary
                : BloomColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected
                ? BloomColors.onSecondary
                : BloomColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
