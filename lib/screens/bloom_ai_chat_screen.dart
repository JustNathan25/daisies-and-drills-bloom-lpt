import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../services/bloom_ai_quiz_service.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';

/// Focused conversational AI tutor & quick-check screen matching the Stitch
/// "Bloom AI Study Chat" design.
///
/// Works seamlessly offline/without an API key using Bloom's verified PRC LET
/// study modules + question bank, and automatically upgrades to live Gemini
/// responses through [BloomAiQuizService] when enabled on Supabase.
class BloomAiChatScreen extends StatefulWidget {
  const BloomAiChatScreen({
    super.key,
    required this.appState,
    this.initialRemainingDrills,
    this.onRemainingChanged,
    this.onStartQuiz,
  });

  final BloomAppState appState;
  final int? initialRemainingDrills;
  final ValueChanged<int>? onRemainingChanged;
  final void Function({
    required String quizKey,
    required String title,
    required String subtitle,
    required List<LptQuestion> questions,
    required QuizMode mode,
    LptSubject? subject,
  })? onStartQuiz;

  @override
  State<BloomAiChatScreen> createState() => _BloomAiChatScreenState();
}

class _ChatSection {
  const _ChatSection({
    required this.tag,
    required this.lead,
    required this.body,
    this.highlightTag = false,
  });

  final String tag;
  final String lead;
  final String body;
  final bool highlightTag;
}

class _ChatQuickCheck {
  const _ChatQuickCheck({
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.rationale,
  });

  final String question;
  final List<String> choices;
  final int correctIndex;
  final String rationale;
}

class _ChatEntry {
  _ChatEntry({
    required this.id,
    required this.isUser,
    required this.text,
    this.sections = const [],
    this.quickCheck,
    this.drillQuestions = const [],
    this.drillTitle,
    this.drillSubtitle,
    this.statusNote,
  });

  final String id;
  final bool isUser;
  final String text;
  final List<_ChatSection> sections;
  final _ChatQuickCheck? quickCheck;
  final List<LptQuestion> drillQuestions;
  final String? drillTitle;
  final String? drillSubtitle;
  final String? statusNote;
  int? selectedChoiceIndex;
}

class _BloomAiChatScreenState extends State<BloomAiChatScreen> {
  static final RegExp _tokenSplitRe = RegExp(r'[^a-z0-9]+');
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatEntry> _messages = [];
  bool _isSending = false;
  late int _remainingDrills;

  @override
  void initState() {
    super.initState();
    _remainingDrills = widget.initialRemainingDrills ??
        BloomAiQuizService.dailyFreeAiLimit;
    _seedInitialDemoConversation();
    if (widget.initialRemainingDrills == null &&
        widget.appState.isSignedIn &&
        !widget.appState.isPreviewMode) {
      BloomAiQuizService.fetchRemainingAiQuota().then((rem) {
        if (!mounted) return;
        setState(() => _remainingDrills = rem);
        widget.onRemainingChanged?.call(rem);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _seedInitialDemoConversation() {
    _messages
      ..clear()
      ..add(
        _ChatEntry(
          id: 'seed_user_1',
          isUser: true,
          text:
              'Compare Piaget and Vygotsky for ProfEd, then give me 1 quick board question.',
        ),
      )
      ..add(
        _ChatEntry(
          id: 'seed_ai_1',
          isUser: false,
          text: '',
          sections: const [
            _ChatSection(
              tag: 'Jean Piaget',
              lead: 'Individual stages:',
              body:
                  'Children construct knowledge independently through 4 fixed stages (Sensorimotor to Formal Operational).',
              highlightTag: true,
            ),
            _ChatSection(
              tag: 'Lev Vygotsky',
              lead: 'Social scaffolding:',
              body:
                  'Learning happens first with a More Knowledgeable Other (MKO) inside the Zone of Proximal Development (ZPD).',
            ),
          ],
          quickCheck: const _ChatQuickCheck(
            question:
                'Teacher Ana gives hints to a student until they can solve fractions alone. Which concept applies?',
            choices: [
              'Conservation',
              'Scaffolding (ZPD)',
            ],
            correctIndex: 1,
            rationale:
                'Correct! Scaffolding supports a learner inside their Zone of Proximal Development until they achieve independence.',
          ),
        ),
      );
  }

  List<String> get _starterPrompts {
    final major = widget.appState.cmsMajorTag;
    return [
      'Compare Piaget and Vygotsky',
      'RA 7836 vs RA 4670',
      'Assessment of Learning',
      if (major != null && major.isNotEmpty) '$major board scenarios',
    ];
  }

  void _startNewChat() {
    setState(() {
      _messages.clear();
      _inputController.clear();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  StudyModule? _findMatchingModule(String query) {
    final q = query.toLowerCase();
    final tokens = q
        .split(_tokenSplitRe)
        .where((t) => t.length >= 3)
        .toList();
    if (tokens.isEmpty) return null;

    StudyModule? best;
    var bestScore = 0;
    for (final m in widget.appState.modules) {
      final hay = [
        m.title,
        m.subCategory,
        m.summary,
        ...m.keyPoints,
        m.mnemonicTitle ?? '',
        m.mnemonicBody ?? '',
      ].join(' ').toLowerCase();
      var score = 0;
      for (final t in tokens) {
        if (hay.contains(t)) score += 2;
        if (m.title.toLowerCase().contains(t)) score += 3;
      }
      if (score > bestScore) {
        bestScore = score;
        best = m;
      }
    }
    return bestScore >= 2 ? best : null;
  }

  List<_ChatSection> _buildSectionsFrom(
    String prompt,
    StudyModule? module,
    List<LptQuestion> questions,
  ) {
    final sections = <_ChatSection>[];
    if (module != null) {
      if (module.comparisons.isNotEmpty) {
        for (int i = 0; i < module.comparisons.length && i < 2; i++) {
          final c = module.comparisons[i];
          sections.add(
            _ChatSection(
              tag: '${c.leftLabel} vs. ${c.rightLabel}',
              lead: 'Key Difference:',
              body: c.keyDifference,
              highlightTag: i == 0,
            ),
          );
        }
      } else {
        for (int i = 0; i < module.keyPoints.length && i < 2; i++) {
          sections.add(
            _ChatSection(
              tag: i == 0 ? module.subCategory : 'Key Takeaway',
              lead: i == 0 ? '${module.subject.shortLabel} Core:' : 'Remember:',
              body: module.keyPoints[i],
              highlightTag: i == 0,
            ),
          );
        }
      }
      if (module.examTrap != null && module.examTrap!.trim().isNotEmpty) {
        sections.add(
          _ChatSection(
            tag: 'Board Exam Trap',
            lead: 'Watch out:',
            body: module.examTrap!.trim(),
          ),
        );
      }
    } else if (questions.isNotEmpty) {
      final first = questions.first;
      sections.add(
        _ChatSection(
          tag: first.subCategory,
          lead: '${first.topic}:',
          body: first.rationale.isNotEmpty
              ? first.rationale
              : 'Focus on the PRC LET competencies under ${first.subCategory}.',
          highlightTag: true,
        ),
      );
      if (questions.length > 1 && questions[1].rationale.isNotEmpty) {
        sections.add(
          _ChatSection(
            tag: questions[1].subject.shortLabel,
            lead: '${questions[1].topic}:',
            body: questions[1].rationale,
          ),
        );
      }
    } else {
      sections.add(
        _ChatSection(
          tag: 'Bloom Study Note',
          lead: 'Study Focus:',
          body:
              'Here is a focused LET review starter for "$prompt". Try naming a specific PRC topic, theorist, or Republic Act (e.g. RA 7836, Piaget, Assessment) for targeted board items.',
          highlightTag: true,
        ),
      );
    }
    return sections;
  }

  Future<void> _sendPrompt([String? preset]) async {
    if (_isSending) return;
    final prompt = (preset ?? _inputController.text).trim();
    if (prompt.isEmpty) return;

    _inputController.clear();
    FocusScope.of(context).unfocus();

    final nowId = DateTime.now().microsecondsSinceEpoch.toString();
    setState(() {
      _isSending = true;
      _messages.add(
        _ChatEntry(
          id: 'u_$nowId',
          isUser: true,
          text: prompt,
        ),
      );
    });
    _scrollToBottom();

    try {
      final matchedModule = _findMatchingModule(prompt);
      final drillResult = await BloomAiQuizService.generateDrill(
        appState: widget.appState,
        rawPrompt: prompt,
        count: 5,
        difficultyPref: 'adaptive',
      );
      if (!mounted) return;

      if (drillResult.remainingAiToday != null) {
        _remainingDrills = drillResult.remainingAiToday!;
        widget.onRemainingChanged?.call(_remainingDrills);
      }

      final sections = _buildSectionsFrom(
        prompt,
        matchedModule,
        drillResult.questions,
      );

      _ChatQuickCheck? quickCheck;
      if (drillResult.questions.isNotEmpty) {
        final q = drillResult.questions.first;
        quickCheck = _ChatQuickCheck(
          question: q.prompt,
          choices: q.choices,
          correctIndex: q.correctIndex,
          rationale: q.rationale.isNotEmpty
              ? q.rationale
              : 'Review this competency carefully for the PRC LET.',
        );
      } else if (matchedModule != null &&
          matchedModule.quickChecks.isNotEmpty) {
        final qc = matchedModule.quickChecks.first;
        quickCheck = _ChatQuickCheck(
          question: qc.prompt,
          choices: qc.options,
          correctIndex: qc.correctIndex,
          rationale: qc.rationale,
        );
      }

      setState(() {
        _messages.add(
          _ChatEntry(
            id: 'a_$nowId',
            isUser: false,
            text: '',
            sections: sections,
            quickCheck: quickCheck,
            drillQuestions: drillResult.questions,
            drillTitle: drillResult.title,
            drillSubtitle: drillResult.subtitle,
            statusNote: drillResult.statusNote,
          ),
        );
      });
      _scrollToBottom();
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Widget _buildTopBar(BuildContext context, ColorScheme cs) {
    return Material(
      color: cs.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: cs.outlineVariant),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BloomSpacing.pageMargin,
              vertical: 12,
            ),
            child: Row(
              children: [
                // Back button
                InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.full),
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
                // Centered Bloom AI identity
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: BloomColors.primary,
                          borderRadius: BorderRadius.circular(BloomRadius.sm),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          size: 17,
                          color: BloomColors.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Bloom AI',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BloomTypography.titleMd(
                                color: cs.secondary,
                              ).copyWith(height: 1.15),
                            ),
                            Text(
                              '$_remainingDrills / ${BloomAiQuizService.dailyFreeAiLimit} drills left today',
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
                    ],
                  ),
                ),
                const SizedBox(width: BloomSpacing.sm),
                // New Chat button
                Tooltip(
                  message: 'Start new study chat',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                    onTap: _startNewChat,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Icon(
                        Icons.edit_note_rounded,
                        size: 20,
                        color: cs.secondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme cs) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BloomSpacing.lg,
          vertical: BloomSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 26,
                color: cs.secondary,
              ),
            ),
            const SizedBox(height: BloomSpacing.md),
            Text(
              'What do you want to master?',
              textAlign: TextAlign.center,
              style: BloomTypography.headlineMd(color: cs.secondary),
            ),
            const SizedBox(height: 6),
            Text(
              'Ask for a quick comparison, mnemonic, or custom 5-item board drill.',
              textAlign: TextAlign.center,
              style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: BloomSpacing.lg),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: _starterPrompts
                  .map(
                    (prompt) => ActionChip(
                      label: Text(
                        prompt,
                        style: BloomTypography.labelMd(color: cs.secondary),
                      ),
                      backgroundColor: cs.surfaceContainerLowest,
                      side: BorderSide(color: cs.outlineVariant),
                      onPressed: _isSending ? null : () => _sendPrompt(prompt),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserBubble(ColorScheme cs, _ChatEntry entry) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          margin: const EdgeInsets.only(left: 36),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(BloomRadius.xl),
              topRight: Radius.circular(BloomRadius.xl),
              bottomLeft: Radius.circular(BloomRadius.xl),
              bottomRight: Radius.circular(BloomRadius.sm),
            ),
            border: Border.all(
              color: BloomColors.primary.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: BloomColors.secondary.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            entry.text,
            style: BloomTypography.bodyMd(color: cs.secondary),
          ),
        ),
      ),
    );
  }

  Widget _buildAiReply(ColorScheme cs, _ChatEntry entry) {
    final qc = entry.quickCheck;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bloom AI label row
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: BloomColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: BloomColors.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Bloom AI',
                    style: BloomTypography.labelLg(color: cs.secondary),
                  ),
                ],
              ),
              const SizedBox(height: BloomSpacing.xs),

              // Structured Notebook Comparison / Study Card
              if (entry.sections.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(BloomSpacing.md),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: cs.outlineVariant),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int i = 0; i < entry.sections.length; i++) ...[
                        if (i > 0) ...[
                          const SizedBox(height: BloomSpacing.sm),
                          Divider(height: 1, color: cs.outlineVariant),
                          const SizedBox(height: BloomSpacing.sm),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: entry.sections[i].highlightTag
                                ? cs.primaryContainer
                                : cs.surfaceContainer,
                            borderRadius:
                                BorderRadius.circular(BloomRadius.full),
                          ),
                          child: Text(
                            entry.sections[i].tag,
                            style: BloomTypography.labelSm(
                              color: entry.sections[i].highlightTag
                                  ? cs.onPrimaryContainer
                                  : cs.secondary,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text.rich(
                          TextSpan(
                            style: BloomTypography.bodyMd(color: cs.onSurface),
                            children: [
                              TextSpan(
                                text: '${entry.sections[i].lead} ',
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ).copyWith(fontSize: 14),
                              ),
                              TextSpan(text: entry.sections[i].body),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              // Embedded Interactive Quick Check Card
              if (qc != null) ...[
                const SizedBox(height: BloomSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(BloomSpacing.md),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(BloomRadius.xl),
                    border: Border.all(color: cs.secondary, width: 1.6),
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.secondary.withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.full),
                            ),
                            child: Text(
                              'Quick Check',
                              style: BloomTypography.labelSm(
                                color: cs.onPrimaryContainer,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            '1 / 1',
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
                      const SizedBox(height: BloomSpacing.xs),
                      Text(
                        qc.question,
                        style: BloomTypography.titleMd(color: cs.secondary),
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      for (int idx = 0; idx < qc.choices.length; idx++) ...[
                        if (idx > 0) const SizedBox(height: 6),
                        _QuickCheckOptionButton(
                          letter: String.fromCharCode(65 + idx),
                          label: qc.choices[idx],
                          state: entry.selectedChoiceIndex == null
                              ? _ChoiceVisualState.idle
                              : (idx == entry.selectedChoiceIndex
                                  ? (idx == qc.correctIndex
                                      ? _ChoiceVisualState.correct
                                      : _ChoiceVisualState.wrong)
                                  : (idx == qc.correctIndex
                                      ? _ChoiceVisualState.correctHint
                                      : _ChoiceVisualState.idle)),
                          onTap: () {
                            setState(() {
                              entry.selectedChoiceIndex = idx;
                            });
                          },
                        ),
                      ],
                      if (entry.selectedChoiceIndex != null) ...[
                        const SizedBox(height: BloomSpacing.sm),
                        Text(
                          entry.selectedChoiceIndex == qc.correctIndex
                              ? qc.rationale
                              : 'Not quite — try ${String.fromCharCode(65 + qc.correctIndex)}. ${qc.rationale}',
                          style: BloomTypography.bodyMd(
                            color: entry.selectedChoiceIndex == qc.correctIndex
                                ? BloomColors.success
                                : BloomColors.error,
                          ).copyWith(fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // Optional full 5-item Drill launch pill when real questions matched
              if (entry.drillQuestions.isNotEmpty &&
                  widget.onStartQuiz != null) ...[
                const SizedBox(height: BloomSpacing.xs),
                Material(
                  color: BloomColors.primary,
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onStartQuiz!(
                        quizKey: 'ai_chat_${entry.id}',
                        title: entry.drillTitle ?? 'Bloom AI Study Drill',
                        subtitle: entry.drillSubtitle ??
                            '${entry.drillQuestions.length} targeted LET items',
                        questions: entry.drillQuestions,
                        mode: QuizMode.practice,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 16,
                            color: BloomColors.onPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Start ${entry.drillQuestions.length}-Item Drill',
                            style: BloomTypography.labelMd(
                              color: BloomColors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomComposer(BuildContext context, ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
          top: BorderSide(color: cs.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                BloomSpacing.pageMargin,
                10,
                BloomSpacing.pageMargin,
                12,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(BloomRadius.xl),
                  border: Border.all(color: cs.outlineVariant, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.secondary.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        enabled: !_isSending,
                        textInputAction: TextInputAction.send,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(200),
                        ],
                        onSubmitted: (_) => _sendPrompt(),
                        decoration: InputDecoration(
                          hintText: 'Ask Bloom AI any LPT topic...',
                          hintStyle: BloomTypography.bodyMd(color: cs.outline),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: BloomColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _isSending ? null : () => _sendPrompt(),
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: _isSending
                              ? const Padding(
                                  padding: EdgeInsets.all(9),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BloomColors.onPrimary,
                                  ),
                                )
                              : const Icon(
                                  Icons.arrow_upward_rounded,
                                  size: 19,
                                  color: BloomColors.onPrimary,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Column(
        children: [
          _buildTopBar(context, cs),
          Expanded(
            child: _messages.isEmpty
                ? SingleChildScrollView(
                    child: _buildEmptyState(context, cs),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(
                          BloomSpacing.pageMargin,
                          BloomSpacing.md,
                          BloomSpacing.pageMargin,
                          BloomSpacing.xl,
                        ),
                        itemCount: _messages.length + (_isSending ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: BloomSpacing.md),
                        itemBuilder: (context, index) {
                          if (index == _messages.length) {
                            return Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: BloomColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
                                    color: BloomColors.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Bloom AI is preparing your study card...',
                                  style: BloomTypography.bodyMd(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            );
                          }
                          final entry = _messages[index];
                          return entry.isUser
                              ? _buildUserBubble(cs, entry)
                              : _buildAiReply(cs, entry);
                        },
                      ),
                    ),
                  ),
          ),
          _buildBottomComposer(context, cs),
        ],
      ),
    );
  }
}

enum _ChoiceVisualState { idle, correct, correctHint, wrong }

class _QuickCheckOptionButton extends StatelessWidget {
  const _QuickCheckOptionButton({
    required this.letter,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String label;
  final _ChoiceVisualState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bg = cs.surfaceContainerLow;
    Color border = cs.outlineVariant;
    Color fg = cs.onSurface;

    switch (state) {
      case _ChoiceVisualState.correct:
      case _ChoiceVisualState.correctHint:
        bg = cs.primaryContainer;
        border = cs.secondary;
        fg = cs.secondary;
        break;
      case _ChoiceVisualState.wrong:
        bg = BloomColors.errorContainer;
        border = BloomColors.error;
        fg = BloomColors.onErrorContainer;
        break;
      case _ChoiceVisualState.idle:
        break;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(BloomRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(BloomRadius.md),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(BloomRadius.md),
            border: Border.all(color: border),
          ),
          child: Text(
            '$letter. $label',
            style: BloomTypography.labelMd(color: fg),
          ),
        ),
      ),
    );
  }
}
