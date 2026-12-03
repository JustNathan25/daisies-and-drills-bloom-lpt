import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/home_widget_bridge.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Home Screen Widget Settings & Live Preview matching the Google Stitch
/// "Daily Quiz Home Widget" design. Lets users pin the native Android widget
/// with one tap and configure subject source, theme, streak display, and refresh pace.
class HomeWidgetSettingsScreen extends StatefulWidget {
  const HomeWidgetSettingsScreen({
    super.key,
    required this.appState,
    this.onOpenApp,
  });

  final BloomAppState appState;
  final VoidCallback? onOpenApp;

  @override
  State<HomeWidgetSettingsScreen> createState() =>
      _HomeWidgetSettingsScreenState();
}

class _HomeWidgetSettingsScreenState extends State<HomeWidgetSettingsScreen> {
  int? _previewSelectedIndex;
  bool _pinning = false;

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handlePinWidget() async {
    setState(() => _pinning = true);
    final pinned = await widget.appState.pinHomeWidget();
    if (!mounted) return;
    setState(() => _pinning = false);
    if (pinned) {
      _showSnack('Confirm in the system prompt to add Today\'s Mini Drill to your home screen.');
    } else {
      _showSnack(
        'Long-press your phone\'s home screen → Widgets → Daisies&Drills → Today\'s Mini Drill.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final appState = widget.appState;
        final question = appState.currentWidgetQuestion;
        final isDarkPreview = appState.widgetDarkTheme;

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: AppBar(
            title: Text(
              'Home Screen Widget',
              style: BloomTypography.titleLg(color: cs.secondary),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.md,
              BloomSpacing.pageMargin,
              BloomSpacing.section,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Live Preview',
                  style: BloomTypography.labelLg(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: BloomSpacing.sm),

                // Exact Google Stitch "Daily Quiz Home Widget" Interactive Preview
                _StitchWidgetLivePreview(
                  question: question,
                  streakDays: appState.streakDays,
                  showStreak: appState.widgetShowStreak,
                  darkMode: isDarkPreview,
                  selectedIndex: _previewSelectedIndex,
                  onSelectOption: (idx) {
                    if (_previewSelectedIndex != null) return;
                    setState(() => _previewSelectedIndex = idx);
                  },
                  onOpenApp: () {
                    if (widget.onOpenApp != null) {
                      widget.onOpenApp!();
                    } else {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                ),

                const SizedBox(height: BloomSpacing.lg),

                // Primary Action: One-Tap Add to Phone Home Screen
                BloomPrimaryButton(
                  label: _pinning
                      ? 'Opening Home Screen Picker...'
                      : 'Add Widget to Home Screen',
                  icon: Icons.widgets_outlined,
                  onPressed: _pinning ? null : _handlePinWidget,
                ),
                const SizedBox(height: BloomSpacing.sm),
                BloomSecondaryButton(
                  label: 'Load Next Question Now',
                  icon: Icons.refresh,
                  onPressed: () async {
                    setState(() => _previewSelectedIndex = null);
                    await appState.cycleNextWidgetQuestion();
                    _showSnack('Home screen widget updated with a new LPT question.');
                  },
                ),
                const SizedBox(height: BloomSpacing.sm),
                BloomSecondaryButton(
                  label: 'Add Lock / Home Motivation Widget',
                  icon: Icons.format_quote_rounded,
                  onPressed: () async {
                    final pinned =
                        await HomeWidgetBridge.requestPinMotivationWidget();
                    if (!mounted) return;
                    _showSnack(
                      pinned
                          ? 'Bloom LPT Motivation widget ready — confirm on your launcher (or add from your Lock Screen widget picker).'
                          : 'Add "Bloom LPT Motivation" from your phone’s Lock Screen or Home Screen widget picker.',
                    );
                  },
                ),

                const SizedBox(height: BloomSpacing.xl),

                Text(
                  'Widget Settings',
                  style: BloomTypography.headlineMd(color: cs.secondary),
                ),
                const SizedBox(height: BloomSpacing.md),

                // Settings Card
                BloomCard(
                  radius: BloomRadius.xl,
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Question Subject Source
                      Padding(
                        padding: const EdgeInsets.all(BloomSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Question Source',
                              style: BloomTypography.titleMd(color: cs.onSurface),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Choose which PRC LET area appears on your home screen',
                              style: BloomTypography.bodyMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.md),
                            Wrap(
                              spacing: BloomSpacing.sm,
                              runSpacing: BloomSpacing.sm,
                              children: [
                                _SettingChip(
                                  label: 'Smart Adaptive',
                                  selected:
                                      appState.widgetSubjectFilter == 'adaptive',
                                  onTap: () {
                                    setState(() => _previewSelectedIndex = null);
                                    appState.setWidgetSubjectFilter('adaptive');
                                  },
                                ),
                                _SettingChip(
                                  label: 'GenEd',
                                  selected:
                                      appState.widgetSubjectFilter == 'genEd',
                                  onTap: () {
                                    setState(() => _previewSelectedIndex = null);
                                    appState.setWidgetSubjectFilter('genEd');
                                  },
                                ),
                                _SettingChip(
                                  label: 'ProfEd',
                                  selected:
                                      appState.widgetSubjectFilter == 'profEd',
                                  onTap: () {
                                    setState(() => _previewSelectedIndex = null);
                                    appState.setWidgetSubjectFilter('profEd');
                                  },
                                ),
                                if (appState.level == LptLevel.secondary)
                                  _SettingChip(
                                    label: 'Specialization',
                                    selected: appState.widgetSubjectFilter ==
                                        'specialization',
                                    onTap: () {
                                      setState(
                                        () => _previewSelectedIndex = null,
                                      );
                                      appState.setWidgetSubjectFilter(
                                        'specialization',
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),

                      // 2. Show Daily Streak Toggle
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BloomSpacing.lg,
                          vertical: BloomSpacing.sm,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: BloomColors.surfaceContainerLowest,
                          activeTrackColor: BloomColors.primary,
                          title: Text(
                            'Show Daily Streak',
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          subtitle: Text(
                            'Display your streak counter in the widget footer',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          value: appState.widgetShowStreak,
                          onChanged: (v) => appState.setWidgetShowStreak(v),
                        ),
                      ),
                      const Divider(height: 1),

                      // 3. Widget Theme Toggle
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BloomSpacing.lg,
                          vertical: BloomSpacing.sm,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: BloomColors.surfaceContainerLowest,
                          activeTrackColor: BloomColors.primary,
                          title: Text(
                            'Dark Widget Theme',
                            style: BloomTypography.titleMd(color: cs.onSurface),
                          ),
                          subtitle: Text(
                            'Use warm espresso card style on your home screen',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          value: appState.widgetDarkTheme,
                          onChanged: (v) => appState.setWidgetDarkTheme(v),
                        ),
                      ),
                      const Divider(height: 1),

                      // 4. Auto-Refresh Cadence
                      Padding(
                        padding: const EdgeInsets.all(BloomSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Auto-Refresh Schedule',
                              style: BloomTypography.titleMd(color: cs.onSurface),
                            ),
                            const SizedBox(height: BloomSpacing.sm),
                            Wrap(
                              spacing: BloomSpacing.sm,
                              children: [
                                for (final opt in [
                                  (label: 'Every 6h', hours: 6),
                                  (label: 'Every 12h', hours: 12),
                                  (label: 'Daily', hours: 24),
                                ])
                                  _SettingChip(
                                    label: opt.label,
                                    selected:
                                        appState.widgetRefreshHours == opt.hours,
                                    onTap: () => appState
                                        .setWidgetRefreshHours(opt.hours),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StitchWidgetLivePreview extends StatelessWidget {
  const _StitchWidgetLivePreview({
    required this.question,
    required this.streakDays,
    required this.showStreak,
    required this.darkMode,
    required this.selectedIndex,
    required this.onSelectOption,
    required this.onOpenApp,
  });

  final LptQuestion question;
  final int streakDays;
  final bool showStreak;
  final bool darkMode;
  final int? selectedIndex;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onOpenApp;

  @override
  Widget build(BuildContext context) {
    final cardBg = darkMode
        ? BloomColors.darkSurfaceCard
        : BloomColors.surfaceContainerLowest;
    final borderColor =
        darkMode ? BloomColors.darkOutlineVariant : BloomColors.outlineVariant;
    final titleColor =
        darkMode ? const Color(0xFFFFD873) : BloomColors.secondary;
    final bodyColor =
        darkMode ? BloomColors.darkOnSurface : BloomColors.onSurface;
    final mutedColor = darkMode
        ? BloomColors.darkOnSurfaceVariant
        : BloomColors.onSurfaceVariant;
    final defaultOptBg = darkMode
        ? BloomColors.darkSurfaceLow
        : BloomColors.surfaceContainerLow;

    const letters = ['A.', 'B.', 'C.', 'D.'];
    final answered = selectedIndex != null;
    final isCorrect = selectedIndex == question.correctIndex;

    final statusText = answered
        ? (isCorrect
            ? 'Correct! Daily drill complete.'
            : 'Good try! Review in app.')
        : (showStreak
            ? '$streakDays-day streak • Tap to answer'
            : 'Tap an option to answer');

    final statusColor = answered
        ? (isCorrect ? BloomColors.success : BloomColors.error)
        : mutedColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(BloomSpacing.lg),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(BloomRadius.xl),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x143A1D0C),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/app_logo.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: 84,
                    cacheHeight: 84,
                  ),
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Expanded(
                child: Text(
                  "Today's Mini Drill",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BloomTypography.titleMd(color: titleColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: BloomSpacing.md),

          // Question Prompt
          Text(
            question.prompt,
            style: BloomTypography.titleLg(color: titleColor),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: BloomSpacing.md),

          // Compact 2x2 Answer Choices
          for (var row = 0; row < 2; row++) ...[
            if (row == 1) const SizedBox(height: BloomSpacing.sm),
            Row(
              children: [
                for (var col = 0; col < 2; col++) ...[
                  if (col == 1) const SizedBox(width: BloomSpacing.sm),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final idx = row * 2 + col;
                        final choiceText = idx < question.choices.length
                            ? question.choices[idx]
                            : '';
                        Color optBg = defaultOptBg;
                        Color optBorder = borderColor;
                        Color optText = bodyColor;

                        if (answered) {
                          if (idx == question.correctIndex) {
                            optBg = BloomColors.successContainer;
                            optBorder = BloomColors.success;
                            optText = BloomColors.onSuccessContainer;
                          } else if (idx == selectedIndex) {
                            optBg = BloomColors.errorContainer;
                            optBorder = BloomColors.error;
                            optText = BloomColors.onErrorContainer;
                          }
                        }

                        return InkWell(
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                          onTap: () => onSelectOption(idx),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: optBg,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.md),
                              border: Border.all(color: optBorder),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  letters[idx],
                                  style: BloomTypography.labelMd(
                                    color: answered &&
                                            (idx == question.correctIndex ||
                                                idx == selectedIndex)
                                        ? optText
                                        : titleColor,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    choiceText,
                                    style:
                                        BloomTypography.bodyMd(color: optText),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],

          const SizedBox(height: BloomSpacing.md),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: BloomSpacing.sm),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.local_florist,
                      size: 14,
                      color: answered ? statusColor : titleColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        statusText,
                        style: BloomTypography.labelMd(color: statusColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BloomSpacing.sm),
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.sm),
                  onTap: onOpenApp,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Open App',
                      style: BloomTypography.labelMd(color: titleColor),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingChip extends StatelessWidget {
  const _SettingChip({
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
          color: selected ? BloomColors.primary : cs.surfaceContainer,
          borderRadius: BorderRadius.circular(BloomRadius.full),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected ? BloomColors.onPrimary : cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
