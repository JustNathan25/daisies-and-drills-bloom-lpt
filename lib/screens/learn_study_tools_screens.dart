import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

/// Shared bottom sheet for adding/editing a learner's personal note or mnemonic
/// on any study lesson.
Future<void> showEditLessonNoteSheet(
  BuildContext context, {
  required BloomAppState appState,
  required StudyModule module,
}) async {
  final cs = Theme.of(context).colorScheme;
  final controller =
      TextEditingController(text: appState.noteForModule(module.id));

  final saved = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            BloomSpacing.xl,
            BloomSpacing.md,
            BloomSpacing.xl,
            BloomSpacing.xl + bottomInset,
          ),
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
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.lg),
              Text(
                'My Study Note',
                style: BloomTypography.headlineMd(color: cs.secondary),
              ),
              const SizedBox(height: 2),
              Text(
                module.title,
                style: BloomTypography.labelMd(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: BloomSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 4,
                minLines: 3,
                maxLength: 320,
                decoration: InputDecoration(
                  hintText:
                      'Write your own mnemonic, formula, or key takeaway in your own words...',
                  filled: true,
                  fillColor: cs.surfaceContainerLowest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(BloomRadius.md),
                    borderSide: BorderSide(color: cs.outlineVariant),
                  ),
                ),
              ),
              const SizedBox(height: BloomSpacing.md),
              Row(
                children: [
                  if (appState.noteForModule(module.id).isNotEmpty) ...[
                    OutlinedButton(
                      onPressed: () => Navigator.pop(sheetCtx, ''),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.error,
                        side: BorderSide(color: cs.error.withValues(alpha: 0.4)),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                        ),
                      ),
                      child: const Text('Clear'),
                    ),
                    const SizedBox(width: BloomSpacing.sm),
                  ],
                  Expanded(
                    child: BloomPrimaryButton(
                      label: 'Save Note',
                      icon: Icons.check_rounded,
                      onPressed: () =>
                          Navigator.pop(sheetCtx, controller.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  controller.dispose();
  if (saved != null) {
    await appState.setModuleNote(module.id, saved);
  }
}

// =============================================================================
// 1. FLASHCARDS DASHBOARD (Stitch Minimalist Stacked Card + Hint + Quick Tip)
// =============================================================================
class FlashcardDeckScreen extends StatefulWidget {
  const FlashcardDeckScreen({super.key, required this.appState});

  final BloomAppState appState;

  @override
  State<FlashcardDeckScreen> createState() => _FlashcardDeckScreenState();
}

enum _FlashcardFilter { all, laws, theorists, genEd, profEd }

class _FlashcardDeckScreenState extends State<FlashcardDeckScreen> {
  _FlashcardFilter _activeFilter = _FlashcardFilter.all;
  late List<_DeckCard> _allCards;
  late List<_DeckCard> _cards;
  late List<_FlashcardFilter> _availableFilters;
  final Set<String> _masteredKeys = <String>{};
  int _index = 0;
  bool _flipped = false;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _allCards = _buildAllCards();
    _cards = List<_DeckCard>.from(_allCards);
    _availableFilters = _FlashcardFilter.values.where((f) {
      if (f == _FlashcardFilter.all) return true;
      return _filteredCards(f).isNotEmpty;
    }).toList(growable: false);
  }

  List<_DeckCard> _buildAllCards() {
    final out = <_DeckCard>[];
    for (final mod in widget.appState.modules) {
      for (var i = 0; i < mod.flashcards.length; i++) {
        final fc = mod.flashcards[i];
        final hay = '${mod.title} ${mod.subCategory} ${fc.front} ${fc.back}'
            .toLowerCase();
        final isLaw = hay.contains('r.a.') ||
            hay.contains('ra ') ||
            hay.contains('republic act') ||
            hay.contains('magna carta') ||
            hay.contains('code of ethics') ||
            hay.contains('constitution') ||
            hay.contains('law') ||
            hay.contains('ppst');
        final isTheorist = hay.contains('piaget') ||
            hay.contains('vygotsky') ||
            hay.contains('erikson') ||
            hay.contains('kohlberg') ||
            hay.contains('bloom') ||
            hay.contains('skinner') ||
            hay.contains('bandura') ||
            hay.contains('bruner') ||
            hay.contains('pavlov') ||
            hay.contains('gardner') ||
            hay.contains('maslow') ||
            hay.contains('thorndike') ||
            hay.contains('theor');

        final hint =
            'Topic: ${mod.subCategory} (${mod.subject.shortLabel}) — recall the key principle from "${mod.title}".';
        final tip = (mod.examTrap != null && mod.examTrap!.trim().isNotEmpty)
            ? mod.examTrap!.trim()
            : (mod.mnemonicBody != null && mod.mnemonicBody!.trim().isNotEmpty)
                ? mod.mnemonicBody!.trim()
                : (mod.keyPoints.isNotEmpty
                    ? mod.keyPoints[i % mod.keyPoints.length]
                    : mod.summary);

        out.add(
          _DeckCard(
            key: '${mod.id}_$i',
            badge: mod.subCategory,
            subject: mod.subject,
            isLaw: isLaw,
            isTheorist: isTheorist,
            front: fc.front,
            back: fc.back,
            hint: hint,
            tip: tip,
          ),
        );
      }
    }
    return out;
  }

  List<_DeckCard> _filteredCards(_FlashcardFilter filter) {
    switch (filter) {
      case _FlashcardFilter.all:
        return List<_DeckCard>.from(_allCards);
      case _FlashcardFilter.laws:
        return _allCards.where((c) => c.isLaw).toList();
      case _FlashcardFilter.theorists:
        return _allCards.where((c) => c.isTheorist).toList();
      case _FlashcardFilter.genEd:
        return _allCards.where((c) => c.subject == LptSubject.genEd).toList();
      case _FlashcardFilter.profEd:
        return _allCards.where((c) => c.subject == LptSubject.profEd).toList();
    }
  }

  String _filterLabel(_FlashcardFilter filter) {
    switch (filter) {
      case _FlashcardFilter.all:
        return 'All';
      case _FlashcardFilter.laws:
        return 'Laws';
      case _FlashcardFilter.theorists:
        return 'Theorists';
      case _FlashcardFilter.genEd:
        return 'GenEd';
      case _FlashcardFilter.profEd:
        return 'ProfEd';
    }
  }

  void _selectFilter(_FlashcardFilter filter) {
    setState(() {
      _activeFilter = filter;
      _cards = _filteredCards(filter);
      _index = 0;
      _flipped = false;
      _showHint = false;
    });
  }

  void _shuffleDeck() {
    if (_cards.isEmpty) return;
    setState(() {
      _cards.shuffle(Random());
      _index = 0;
      _flipped = false;
      _showHint = false;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Flashcard deck shuffled!'),
        ),
      );
  }

  void _stepCard(int delta) {
    if (_cards.isEmpty) return;
    setState(() {
      _index = (_index + delta + _cards.length) % _cards.length;
      _flipped = false;
      _showHint = false;
    });
  }

  void _toggleFlip() {
    setState(() {
      _flipped = !_flipped;
      if (_flipped) _showHint = false;
    });
  }

  void _markGotIt() {
    if (_cards.isEmpty) return;
    setState(() {
      _masteredKeys.add(_cards[_index].key);
      _index = (_index + 1) % _cards.length;
      _flipped = false;
      _showHint = false;
    });
  }

  void _reviewAgain() {
    if (_cards.isEmpty) return;
    setState(() {
      _masteredKeys.remove(_cards[_index].key);
      _index = (_index + 1) % _cards.length;
      _flipped = false;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final availableFilters = _availableFilters;

    final total = _cards.length;
    final currentCard = total > 0 ? _cards[_index % total] : null;
    final masteredInView =
        _cards.where((c) => _masteredKeys.contains(c.key)).length;
    final progressValue = total == 0 ? 0.0 : ((_index % total) + 1) / total;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                // 1. Minimalist Top Bar + Progress + Topic Pills
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BloomSpacing.pageMargin,
                    BloomSpacing.md,
                    BloomSpacing.pageMargin,
                    BloomSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                shape: BoxShape.circle,
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 19,
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'Flashcards',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BloomTypography.titleMd(
                                    color: cs.secondary,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  total == 0
                                      ? '0 cards'
                                      : 'Card ${(_index % total) + 1} of $total • $masteredInView mastered',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: BloomTypography.labelSm(
                                    color: cs.onSurfaceVariant,
                                  ).copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: BloomSpacing.sm),
                          Tooltip(
                            message: 'Shuffle cards',
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                              onTap: _shuffleDeck,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLowest,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: cs.outlineVariant),
                                ),
                                child: Icon(
                                  Icons.shuffle_rounded,
                                  size: 19,
                                  color: cs.secondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(BloomRadius.full),
                        child: SizedBox(
                          height: 6,
                          child: LinearProgressIndicator(
                            value: progressValue,
                            backgroundColor: cs.surfaceContainer,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              BloomColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < availableFilters.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              _FlashcardTopicPill(
                                label: _filterLabel(availableFilters[i]),
                                selected: _activeFilter == availableFilters[i],
                                onTap: () =>
                                    _selectFilter(availableFilters[i]),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Centered Stacked Index Card Stage
                Expanded(
                  child: currentCard == null
                      ? Center(
                          child: Text(
                            'No flashcards in this topic yet.',
                            style: BloomTypography.bodyMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: BloomSpacing.pageMargin,
                            vertical: BloomSpacing.md,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Subtle Stacked Card Layer Behind
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                height: 12,
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLow,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(BloomRadius.xl),
                                  ),
                                  border: Border(
                                    top: BorderSide(color: cs.outlineVariant),
                                    left: BorderSide(color: cs.outlineVariant),
                                    right: BorderSide(color: cs.outlineVariant),
                                  ),
                                ),
                              ),
                              // Active Flashcard
                              Material(
                                color: _flipped
                                    ? cs.primaryContainer
                                    : cs.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.xl),
                                child: InkWell(
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.xl),
                                  onTap: _toggleFlip,
                                  child: Container(
                                    width: double.infinity,
                                    constraints:
                                        const BoxConstraints(minHeight: 330),
                                    padding: const EdgeInsets.all(
                                      BloomSpacing.xl,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        BloomRadius.xl,
                                      ),
                                      border: Border.all(
                                        color: cs.secondary,
                                        width: 1.8,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: BloomColors.secondary
                                              .withValues(alpha: 0.08),
                                          blurRadius: 24,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        // Top Row: Topic Pill + Hint Toggle
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: _flipped
                                                      ? cs.surfaceContainerLowest
                                                      : cs.primaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    BloomRadius.full,
                                                  ),
                                                ),
                                                child: Text(
                                                  currentCard.badge,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      BloomTypography.labelSm(
                                                    color: _flipped
                                                        ? cs.secondary
                                                        : cs.onPrimaryContainer,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (!_flipped) ...[
                                              const SizedBox(width: 8),
                                              Material(
                                                color: _showHint
                                                    ? cs.primaryContainer
                                                    : cs.surfaceContainerLow,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  BloomRadius.full,
                                                ),
                                                child: InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    BloomRadius.full,
                                                  ),
                                                  onTap: () => setState(
                                                    () =>
                                                        _showHint = !_showHint,
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5,
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .lightbulb_outline_rounded,
                                                          size: 15,
                                                          color: cs.secondary,
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          'Hint',
                                                          style: BloomTypography
                                                              .labelSm(
                                                            color: cs.secondary,
                                                          ).copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ] else if (_masteredKeys
                                                .contains(currentCard.key)) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: BloomColors
                                                      .successContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    BloomRadius.full,
                                                  ),
                                                ),
                                                child: Text(
                                                  'Mastered',
                                                  style:
                                                      BloomTypography.labelSm(
                                                    color: BloomColors
                                                        .onSuccessContainer,
                                                  ).copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),

                                        // Center: Front (Term + Optional Hint) OR Back (Meaning + Quick Tip)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: BloomSpacing.lg,
                                          ),
                                          child: !_flipped
                                              ? Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      currentCard.front,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: BloomTypography
                                                          .headlineLg(
                                                        color: cs.secondary,
                                                      ),
                                                    ),
                                                    if (_showHint) ...[
                                                      const SizedBox(
                                                        height: BloomSpacing.md,
                                                      ),
                                                      Container(
                                                        width: double.infinity,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 14,
                                                          vertical: 10,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: cs
                                                              .primaryContainer
                                                              .withValues(
                                                            alpha: 0.7,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            BloomRadius.md,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Hint: ${currentCard.hint}',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: BloomTypography
                                                              .bodyMd(
                                                            color: cs.secondary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                )
                                              : Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      'Meaning',
                                                      style: BloomTypography
                                                          .labelSm(
                                                        color:
                                                            cs.onSurfaceVariant,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      currentCard.back,
                                                      style: BloomTypography
                                                          .headlineMd(
                                                        color: cs.secondary,
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: BloomSpacing.md,
                                                    ),
                                                    Container(
                                                      width: double.infinity,
                                                      padding:
                                                          const EdgeInsets.all(
                                                        12,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: cs
                                                            .surfaceContainerLowest
                                                            .withValues(
                                                          alpha: 0.92,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          BloomRadius.md,
                                                        ),
                                                        border: Border.all(
                                                          color:
                                                              cs.outlineVariant,
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            'Quick Tip',
                                                            style:
                                                                BloomTypography
                                                                    .labelSm(
                                                              color:
                                                                  cs.secondary,
                                                            ).copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 3,
                                                          ),
                                                          Text(
                                                            currentCard.tip,
                                                            style:
                                                                BloomTypography
                                                                    .bodyMd(
                                                              color:
                                                                  cs.onSurface,
                                                            ).copyWith(
                                                              fontSize: 13.5,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),

                                        // Card Bottom Cue
                                        Container(
                                          padding: const EdgeInsets.only(
                                            top: BloomSpacing.sm,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              top: BorderSide(
                                                color: cs.outlineVariant,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _flipped
                                                    ? 'Tap card to see term'
                                                    : 'Tap card to reveal answer',
                                                style: BloomTypography.labelSm(
                                                  color: cs.onSurfaceVariant,
                                                ),
                                              ),
                                              Icon(
                                                Icons.flip_rounded,
                                                size: 18,
                                                color: cs.secondary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                // 3. Bottom Study Controls
                if (currentCard != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      BloomSpacing.pageMargin,
                      BloomSpacing.xs,
                      BloomSpacing.pageMargin,
                      BloomSpacing.md,
                    ),
                    child: !_flipped
                        ? Row(
                            children: [
                              _CircleNavButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: 'Previous card',
                                onTap: () => _stepCard(-1),
                              ),
                              const SizedBox(width: BloomSpacing.sm),
                              Expanded(
                                child: SizedBox(
                                  height: 48,
                                  child: BloomPrimaryButton(
                                    label: 'Show Answer',
                                    icon: Icons.flip_rounded,
                                    onPressed: _toggleFlip,
                                  ),
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.sm),
                              _CircleNavButton(
                                icon: Icons.chevron_right_rounded,
                                tooltip: 'Next card',
                                onTap: () => _stepCard(1),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: _reviewAgain,
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Review Again',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor:
                                          cs.surfaceContainerLowest,
                                      foregroundColor: cs.secondary,
                                      side: BorderSide(
                                        color: cs.outlineVariant,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          BloomRadius.full,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.sm),
                              Expanded(
                                child: SizedBox(
                                  height: 48,
                                  child: BloomPrimaryButton(
                                    label: 'Got It',
                                    icon: Icons.check_circle_rounded,
                                    onPressed: _markGotIt,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardTopicPill extends StatelessWidget {
  const _FlashcardTopicPill({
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
    return Material(
      color: selected ? cs.secondary : cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(BloomRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.full),
            border: Border.all(
              color: selected ? cs.secondary : cs.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: BloomTypography.labelSm(
              color: selected ? cs.onSecondary : cs.onSurfaceVariant,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _CircleNavButton extends StatelessWidget {
  const _CircleNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Icon(icon, size: 22, color: cs.secondary),
          ),
        ),
      ),
    );
  }
}

class _DeckCard {
  const _DeckCard({
    required this.key,
    required this.badge,
    required this.subject,
    required this.isLaw,
    required this.isTheorist,
    required this.front,
    required this.back,
    required this.hint,
    required this.tip,
  });

  final String key;
  final String badge;
  final LptSubject subject;
  final bool isLaw;
  final bool isTheorist;
  final String front;
  final String back;
  final String hint;
  final String tip;
}

// =============================================================================
// 2. LAWS & THEORISTS POCKET INDEX (Instant Search Reference)
// =============================================================================
class LawsAndTheoristsScreen extends StatefulWidget {
  const LawsAndTheoristsScreen({super.key});

  @override
  State<LawsAndTheoristsScreen> createState() => _LawsAndTheoristsScreenState();
}

class _LawsAndTheoristsScreenState extends State<LawsAndTheoristsScreen> {
  final TextEditingController _search = TextEditingController();
  String _category = 'All'; // All, Laws, DepEd, Theorists

  static const List<_PocketRefEntry> _entries = [
    // Education Laws
    _PocketRefEntry(
      code: 'RA 4670',
      category: 'Laws',
      title: 'Magna Carta for Public School Teachers (1966)',
      summary:
          'Protects tenure, academic freedom, study leave (60% salary after 7 years), hardship allowance, and max 6 hours actual daily classroom teaching.',
    ),
    _PocketRefEntry(
      code: 'RA 7836',
      category: 'Laws',
      title: 'Philippine Teachers Professionalization Act (1994)',
      summary:
          'Created the Board for Professional Teachers under PRC and institutionalized the Licensure Examination for Teachers (LET).',
    ),
    _PocketRefEntry(
      code: 'RA 9293',
      category: 'Laws',
      title: 'Amendments to RA 7836 (2004)',
      summary:
          'Allows para-teacher special permits (LET score 70–74%) in shortage areas and mandates refresher courses for inactive teachers.',
    ),
    _PocketRefEntry(
      code: 'RA 10533',
      category: 'Laws',
      title: 'Enhanced Basic Education Act (K to 12, 2013)',
      summary:
          'Mandates Kindergarten, 6 years Elementary, 4 years JHS, 2 years SHS, spiral progression, and Mother Tongue-Based learning.',
    ),
    _PocketRefEntry(
      code: 'RA 10157',
      category: 'Laws',
      title: 'Kindergarten Education Act (2012)',
      summary:
          'Makes Kindergarten mandatory and compulsory for entrance to Grade 1 in all public and private schools.',
    ),
    _PocketRefEntry(
      code: 'RA 10410',
      category: 'Laws',
      title: 'Early Years Act (2013)',
      summary:
          'Recognizes ages 0 to 8 as the first crucial stage of educational development and strengthens ECCD.',
    ),
    _PocketRefEntry(
      code: 'RA 11476',
      category: 'Laws',
      title: 'GMRC and Values Education Act (2020)',
      summary:
          'Institutionalizes Good Manners and Right Conduct (Grades 1–6) and Values Education (Grades 7–10) as core subjects.',
    ),
    _PocketRefEntry(
      code: 'RA 11650',
      category: 'Laws',
      title: 'Inclusive Education Act for Learners with Disabilities (2022)',
      summary:
          'Mandates Zero Reject, Child Find, IEPs, and Inclusive Learning Resource Centers (ILRCs) nationwide.',
    ),
    _PocketRefEntry(
      code: 'RA 11106',
      category: 'Laws',
      title: 'Filipino Sign Language (FSL) Act (2018)',
      summary:
          'Declares FSL as the national sign language and official medium of instruction for Deaf learners.',
    ),
    _PocketRefEntry(
      code: 'RA 1425',
      category: 'Laws',
      title: 'Rizal Law (1956)',
      summary:
          'Mandates the study of Jose Rizal’s life, works, and unabridged Noli Me Tángere & El Filibusterismo.',
    ),
    _PocketRefEntry(
      code: 'RA 7796',
      category: 'Laws',
      title: 'TESDA Act (1994)',
      summary:
          'Establishes TESDA for technical-vocational Competency-Based Training (CBT) and National Certificates.',
    ),

    // DepEd Orders & School Forms
    _PocketRefEntry(
      code: 'DO 8, s. 2015',
      category: 'DepEd',
      title: 'Classroom Assessment Policy (K to 12)',
      summary:
          'Performance Tasks weigh 60% in MAPEH & EPP/TLE, 50% in Languages/AP/EsP, and 40% in Science & Math.',
    ),
    _PocketRefEntry(
      code: 'DO 40, s. 2012',
      category: 'DepEd',
      title: 'DepEd Child Protection Policy',
      summary:
          'Zero tolerance for abuse, bullying, and corporal punishment; mandates Positive Discipline.',
    ),
    _PocketRefEntry(
      code: 'DO 42, s. 2017',
      category: 'DepEd',
      title: 'Philippine Professional Standards for Teachers (PPST)',
      summary:
          'Defines 7 Domains, 37 Strands, and 4 Career Stages: Beginning, Proficient, Highly Proficient, Distinguished.',
    ),
    _PocketRefEntry(
      code: 'DO 35, s. 2016',
      category: 'DepEd',
      title: 'School Learning Action Cells (SLAC)',
      summary:
          'Collaborative school-based professional learning communities where teachers solve shared classroom challenges.',
    ),
    _PocketRefEntry(
      code: 'SF1 / SF2 / SF9 / SF10',
      category: 'DepEd',
      title: 'Essential DepEd School Forms',
      summary:
          'SF1 = School Register; SF2 = Daily Attendance; SF9 (Form 138) = Report Card; SF10 (Form 137) = Permanent Record.',
    ),

    // Key Theorists
    _PocketRefEntry(
      code: 'Jean Piaget',
      category: 'Theorists',
      title: 'Cognitive Development (4 Stages)',
      summary:
          'Sensorimotor (0–2) → Preoperational (2–7, egocentrism) → Concrete Operational (7–11, conservation) → Formal Operational (12+, abstract).',
    ),
    _PocketRefEntry(
      code: 'Lev Vygotsky',
      category: 'Theorists',
      title: 'Sociocultural Theory (ZPD & Scaffolding)',
      summary:
          'Zone of Proximal Development is bridged via graduated Scaffolding from a More Knowledgeable Other (MKO).',
    ),
    _PocketRefEntry(
      code: 'Erik Erikson',
      category: 'Theorists',
      title: 'Psychosocial Development (8 Crises)',
      summary:
          'Preschool = Initiative vs. Guilt; Elementary = Industry vs. Inferiority; Adolescence = Identity vs. Role Confusion.',
    ),
    _PocketRefEntry(
      code: 'Lawrence Kohlberg',
      category: 'Theorists',
      title: 'Moral Development (3 Levels)',
      summary:
          'Pre-conventional (punishment/reward) → Conventional (approval/law & order) → Post-conventional (universal ethics).',
    ),
    _PocketRefEntry(
      code: 'Urie Bronfenbrenner',
      category: 'Theorists',
      title: 'Ecological Systems Theory',
      summary:
          'Microsystem (home/school) → Mesosystem (PTA link) → Exosystem (parent’s job) → Macrosystem (culture/laws) → Chronosystem (time).',
    ),
    _PocketRefEntry(
      code: 'Jacob Kounin',
      category: 'Theorists',
      title: 'Proactive Classroom Management',
      summary:
          'With-it-ness (constant awareness), Overlapping (handling 2 events smoothly), Ripple Effect, Momentum & Smoothness.',
    ),
    _PocketRefEntry(
      code: 'Tyler vs. Taba',
      category: 'Theorists',
      title: 'Curriculum Development Models',
      summary:
          'Tyler = Top-down deductive (starts with Objectives); Taba = Grassroots inductive (teachers Diagnose Learner Needs first).',
    ),
    _PocketRefEntry(
      code: 'Wiggins & McTighe',
      category: 'Theorists',
      title: 'Understanding by Design (Backward Design)',
      summary:
          '1) Identify Desired Results → 2) Determine Acceptable Evidence (Assessment) → 3) Plan Learning Experiences.',
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);
    final q = _search.text.trim().toLowerCase();

    final visible = _entries.where((e) {
      final matchesCat = _category == 'All' || e.category == _category;
      final matchesQ = q.isEmpty ||
          e.code.toLowerCase().contains(q) ||
          e.title.toLowerCase().contains(q) ||
          e.summary.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          BloomLivelyHeader(
            topPadding: BloomSpacing.sm,
            bottomPadding: BloomSpacing.md,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.arrow_back, color: headerFg),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Laws & Theorists Index',
                        style: BloomTypography.headlineMd(color: headerFg),
                      ),
                      Text(
                        'Instant LET pocket reference • Tap any card to copy',
                        style: BloomTypography.labelSm(color: headerSubFg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                BloomSpacing.pageMargin,
                BloomSpacing.md,
                BloomSpacing.pageMargin,
                BloomSpacing.section,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _search,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Search RA 4670, Piaget, SF10, UbD...',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final cat in const [
                                'All',
                                'Laws',
                                'DepEd',
                                'Theorists',
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(cat),
                                    selected: _category == cat,
                                    onSelected: (_) =>
                                        setState(() => _category = cat),
                                    selectedColor: BloomColors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.md),
                        ...visible.map(
                          (entry) => Padding(
                            padding:
                                const EdgeInsets.only(bottom: BloomSpacing.sm),
                            child: BloomCard(
                              onTap: () async {
                                await Clipboard.setData(
                                  ClipboardData(
                                    text:
                                        '${entry.code} — ${entry.title}: ${entry.summary}',
                                  ),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text('Copied ${entry.code}!'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                              },
                              padding: const EdgeInsets.all(BloomSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.full,
                                          ),
                                        ),
                                        child: Text(
                                          entry.code,
                                          style: BloomTypography.metricMd(
                                            color: cs.onPrimaryContainer,
                                          ).copyWith(fontSize: 12),
                                        ),
                                      ),
                                      Text(
                                        entry.category,
                                        style: BloomTypography.labelSm(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    entry.title,
                                    style: BloomTypography.titleMd(
                                      color: cs.secondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    entry.summary,
                                    style: BloomTypography.bodyMd(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PocketRefEntry {
  const _PocketRefEntry({
    required this.code,
    required this.category,
    required this.title,
    required this.summary,
  });

  final String code;
  final String category;
  final String title;
  final String summary;
}

// =============================================================================
// 3. MY STUDY NOTES SCREEN (Personal Study Notebook Across Lessons)
// =============================================================================
class MyStudyNotesScreen extends StatelessWidget {
  const MyStudyNotesScreen({
    super.key,
    required this.appState,
    required this.onOpenLesson,
  });

  final BloomAppState appState;
  final ValueChanged<StudyModule> onOpenLesson;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final notedModules = appState.modules
            .where((m) => appState.noteForModule(m.id).isNotEmpty)
            .toList(growable: false);

        return Scaffold(
          backgroundColor: cs.surface,
          body: Column(
            children: [
              BloomLivelyHeader(
                topPadding: BloomSpacing.sm,
                bottomPadding: BloomSpacing.md,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.arrow_back, color: headerFg),
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'My Study Notes',
                            style: BloomTypography.headlineMd(color: headerFg),
                          ),
                          Text(
                            '${notedModules.length} saved lesson notes & personal mnemonics',
                            style: BloomTypography.labelSm(color: headerSubFg),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    BloomSpacing.pageMargin,
                    BloomSpacing.lg,
                    BloomSpacing.pageMargin,
                    BloomSpacing.section,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: notedModules.isEmpty
                            ? BloomCard(
                                radius: BloomRadius.xl,
                                padding: const EdgeInsets.all(BloomSpacing.xl),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.edit_note_rounded,
                                      size: 40,
                                      color: cs.secondary,
                                    ),
                                    const SizedBox(height: BloomSpacing.sm),
                                    Text(
                                      'No personal study notes yet',
                                      style: BloomTypography.titleLg(
                                        color: cs.secondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Open any 4-step lesson and tap the note icon in the top bar to save your own mnemonics or takeaways!',
                                      textAlign: TextAlign.center,
                                      style: BloomTypography.bodyMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: BloomSpacing.md),
                                    if (appState.modules.isNotEmpty)
                                      BloomPrimaryButton(
                                        label: 'Add Note to First Lesson',
                                        icon: Icons.add_rounded,
                                        onPressed: () =>
                                            showEditLessonNoteSheet(
                                          context,
                                          appState: appState,
                                          module: appState.modules.first,
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            : Column(
                                children: notedModules.map((mod) {
                                  final note = appState.noteForModule(mod.id);
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: BloomSpacing.md,
                                    ),
                                    child: BloomCard(
                                      radius: BloomRadius.xl,
                                      padding:
                                          const EdgeInsets.all(BloomSpacing.md),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  mod.title,
                                                  style:
                                                      BloomTypography.titleMd(
                                                    color: cs.secondary,
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Edit note',
                                                onPressed: () =>
                                                    showEditLessonNoteSheet(
                                                  context,
                                                  appState: appState,
                                                  module: mod,
                                                ),
                                                icon: Icon(
                                                  Icons.edit_outlined,
                                                  size: 18,
                                                  color: cs.secondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            note,
                                            style: BloomTypography.bodyMd(
                                              color: cs.onSurface,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: BloomSpacing.sm,
                                          ),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton.icon(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                onOpenLesson(mod);
                                              },
                                              icon: const Icon(
                                                Icons.menu_book_outlined,
                                                size: 16,
                                              ),
                                              label: const Text('Open Lesson'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
