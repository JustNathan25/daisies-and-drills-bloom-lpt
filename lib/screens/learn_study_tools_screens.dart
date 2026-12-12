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
// 1. COMMUTER FLASHCARD DECK MODE (All Pathway Flashcards + Shuffle + Self-Rate)
// =============================================================================
class FlashcardDeckScreen extends StatefulWidget {
  const FlashcardDeckScreen({super.key, required this.appState});

  final BloomAppState appState;

  @override
  State<FlashcardDeckScreen> createState() => _FlashcardDeckScreenState();
}

class _FlashcardDeckScreenState extends State<FlashcardDeckScreen> {
  LptSubject? _filterSubject;
  late List<_DeckCard> _queue;
  final Set<String> _masteredKeys = <String>{};
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _rebuildQueue(shuffle: true);
  }

  List<_DeckCard> _allCardsForFilter() {
    final out = <_DeckCard>[];
    for (final mod in widget.appState.modules) {
      if (_filterSubject != null && mod.subject != _filterSubject) continue;
      for (var i = 0; i < mod.flashcards.length; i++) {
        out.add(
          _DeckCard(
            key: '${mod.id}_$i',
            badge: mod.moduleLabel,
            front: mod.flashcards[i].front,
            back: mod.flashcards[i].back,
          ),
        );
      }
    }
    return out;
  }

  void _rebuildQueue({required bool shuffle}) {
    final cards = _allCardsForFilter();
    if (shuffle) cards.shuffle(Random());
    setState(() {
      _masteredKeys.clear();
      _queue = cards;
      _flipped = false;
    });
  }

  void _rate({required bool gotIt}) {
    if (_queue.isEmpty) return;
    final current = _queue.first;
    setState(() {
      _queue.removeAt(0);
      if (gotIt) {
        _masteredKeys.add(current.key);
      } else {
        _queue.add(current);
      }
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);
    final total = _allCardsForFilter().length;
    final allDone = _queue.isEmpty && total > 0;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          BloomLivelyHeader(
            topPadding: BloomSpacing.sm,
            bottomPadding: BloomSpacing.md,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                            'Flashcard Deck',
                            style: BloomTypography.headlineMd(color: headerFg),
                          ),
                          Text(
                            '2-minute active recall • ${_masteredKeys.length} / $total mastered',
                            style: BloomTypography.labelSm(color: headerSubFg),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Shuffle deck',
                      onPressed: () => _rebuildQueue(shuffle: true),
                      icon: Icon(Icons.shuffle_rounded, color: headerFg),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Subject Filter Strip
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BloomSpacing.pageMargin,
              BloomSpacing.md,
              BloomSpacing.pageMargin,
              0,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _filterSubject == null,
                    onSelected: (_) {
                      _filterSubject = null;
                      _rebuildQueue(shuffle: true);
                    },
                    selectedColor: BloomColors.primary,
                  ),
                  const SizedBox(width: 8),
                  ...widget.appState.activeSubjects.map(
                    (subj) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(subj.shortLabel),
                        selected: _filterSubject == subj,
                        onSelected: (_) {
                          _filterSubject = subj;
                          _rebuildQueue(shuffle: true);
                        },
                        selectedColor: BloomColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.all(BloomSpacing.pageMargin),
                  child: allDone
                      ? BloomCard(
                          radius: BloomRadius.xl,
                          backgroundColor: BloomColors.successContainer,
                          borderColor:
                              BloomColors.success.withValues(alpha: 0.45),
                          padding: const EdgeInsets.all(BloomSpacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 46,
                                color: BloomColors.success,
                              ),
                              const SizedBox(height: BloomSpacing.sm),
                              Text(
                                'Deck Complete! ($total / $total)',
                                style: BloomTypography.headlineMd(
                                  color: BloomColors.onSuccessContainer,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'You mastered every card in this deck. Shuffle to reinforce again anytime!',
                                textAlign: TextAlign.center,
                                style: BloomTypography.bodyMd(
                                  color: BloomColors.onSuccessContainer,
                                ),
                              ),
                              const SizedBox(height: BloomSpacing.lg),
                              BloomPrimaryButton(
                                label: 'Shuffle & Replay Deck',
                                icon: Icons.shuffle_rounded,
                                onPressed: () => _rebuildQueue(shuffle: true),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BloomProgressBar(
                              value: total == 0
                                  ? 0
                                  : _masteredKeys.length / total,
                            ),
                            const SizedBox(height: BloomSpacing.lg),
                            BloomCard(
                              radius: BloomRadius.xl,
                              onTap: () =>
                                  setState(() => _flipped = !_flipped),
                              backgroundColor: _flipped
                                  ? BloomColors.successContainer
                                  : cs.surfaceContainerLowest,
                              borderColor: _flipped
                                  ? BloomColors.success.withValues(alpha: 0.5)
                                  : BloomColors.primary,
                              padding: const EdgeInsets.all(BloomSpacing.xl),
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(minHeight: 220),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                            color: _flipped
                                                ? BloomColors.success
                                                : cs.primaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                          child: Text(
                                            _flipped
                                                ? 'ANSWER • ${_queue.first.badge}'
                                                : '${_queue.first.badge} • ${_queue.length} left',
                                            style: BloomTypography.labelSm(
                                              color: _flipped
                                                  ? Colors.white
                                                  : cs.onPrimaryContainer,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.flip_rounded,
                                          size: 20,
                                          color: _flipped
                                              ? BloomColors.onSuccessContainer
                                              : cs.secondary,
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: BloomSpacing.lg,
                                      ),
                                      child: Text(
                                        _flipped
                                            ? _queue.first.back
                                            : _queue.first.front,
                                        style: _flipped
                                            ? BloomTypography.bodyLg(
                                                color: BloomColors
                                                    .onSuccessContainer,
                                              )
                                            : BloomTypography.headlineMd(
                                                color: cs.secondary,
                                              ),
                                      ),
                                    ),
                                    Text(
                                      _flipped
                                          ? 'Did you recall it accurately?'
                                          : 'Tap card to reveal answer',
                                      style: BloomTypography.labelSm(
                                        color: _flipped
                                            ? BloomColors.onSuccessContainer
                                                .withValues(alpha: 0.8)
                                            : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: BloomSpacing.lg),
                            if (_flipped)
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _rate(gotIt: false),
                                      icon: const Icon(
                                        Icons.replay_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Practice Again'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: cs.secondary,
                                        side: BorderSide(
                                          color: cs.outlineVariant,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.full,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: BloomSpacing.sm),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _rate(gotIt: true),
                                      icon: const Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Got It!'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: BloomColors.success,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            BloomRadius.full,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              BloomPrimaryButton(
                                label: 'Flip Card',
                                icon: Icons.flip_rounded,
                                onPressed: () =>
                                    setState(() => _flipped = true),
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckCard {
  const _DeckCard({
    required this.key,
    required this.badge,
    required this.front,
    required this.back,
  });

  final String key;
  final String badge;
  final String front;
  final String back;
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
