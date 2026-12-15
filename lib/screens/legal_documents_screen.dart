import 'package:material_ui/material_ui.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

enum LegalDocType { terms, privacy }

/// Opens the offline-ready Terms & User Agreement or Privacy Policy reader.
Future<void> openLegalDocument(
  BuildContext context, {
  required LegalDocType type,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LegalDocumentsScreen(initialDoc: type),
    ),
  );
}

class LegalDocumentsScreen extends StatefulWidget {
  const LegalDocumentsScreen({
    super.key,
    required this.initialDoc,
  });

  final LegalDocType initialDoc;

  @override
  State<LegalDocumentsScreen> createState() => _LegalDocumentsScreenState();
}

class _LegalDocumentsScreenState extends State<LegalDocumentsScreen> {
  late LegalDocType _activeDoc = widget.initialDoc;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerFg = BloomLivelyHeader.foregroundColor(context);
    final headerSubFg = BloomLivelyHeader.subtitleColor(context);
    final isTerms = _activeDoc == LegalDocType.terms;
    final sections = isTerms ? _termsSections : _privacySections;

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
                            isTerms
                                ? 'Terms & User Agreement'
                                : 'Privacy Policy',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BloomTypography.headlineMd(color: headerFg),
                          ),
                          Text(
                            'Effective December 2026 • Daisies & Drills: Bloom LPT',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BloomTypography.labelSm(color: headerSubFg),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BloomSpacing.sm),
                // Switcher between Terms & Privacy
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(BloomRadius.full),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DocTabPill(
                          label: 'Terms & Agreement',
                          selected: isTerms,
                          onTap: () =>
                              setState(() => _activeDoc = LegalDocType.terms),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _DocTabPill(
                          label: 'Privacy Policy',
                          selected: !isTerms,
                          onTap: () =>
                              setState(() => _activeDoc = LegalDocType.privacy),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                BloomSpacing.pageMargin,
                BloomSpacing.lg,
                BloomSpacing.pageMargin,
                BloomSpacing.section,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BloomCard(
                        radius: BloomRadius.xl,
                        backgroundColor: cs.primaryContainer,
                        borderColor: BloomColors.primary,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isTerms
                                  ? Icons.gavel_rounded
                                  : Icons.verified_user_outlined,
                              size: 20,
                              color: cs.secondary,
                            ),
                            const SizedBox(width: BloomSpacing.sm),
                            Expanded(
                              child: Text(
                                isTerms
                                    ? 'By creating an account or using Daisies & Drills: Bloom LPT, you agree to these Terms & User Agreement and our Privacy Policy.'
                                    : 'We respect your privacy under the Philippine Data Privacy Act of 2012 (Republic Act No. 10173). We collect only what is needed to sync your LET review progress.',
                                style: BloomTypography.bodyMd(
                                  color: cs.onPrimaryContainer,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: BloomSpacing.md),
                      for (final s in sections) ...[
                        BloomCard(
                          radius: BloomRadius.xl,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title,
                                style: BloomTypography.titleMd(
                                  color: cs.secondary,
                                ),
                              ),
                              const SizedBox(height: BloomSpacing.xs),
                              Text(
                                s.body,
                                style: BloomTypography.bodyMd(
                                  color: cs.onSurface,
                                ).copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.md),
                      ],
                      Text(
                        'Official Web Copies:\nhttps://daisiesanddrills.vercel.app/terms.html\nhttps://daisiesanddrills.vercel.app/privacy.html',
                        textAlign: TextAlign.center,
                        style: BloomTypography.labelSm(
                          color: cs.onSurfaceVariant,
                        ),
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

class _DocTabPill extends StatelessWidget {
  const _DocTabPill({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? cs.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(BloomRadius.full),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: BloomTypography.labelMd(
            color: selected ? cs.onSecondary : cs.secondary,
          ),
        ),
      ),
    );
  }
}

class _LegalSection {
  const _LegalSection(this.title, this.body);
  final String title;
  final String body;
}

const List<_LegalSection> _termsSections = [
  _LegalSection(
    '1. Acceptance of Terms',
    'By creating an account, signing in, or using Daisies & Drills: Bloom LPT (the "App"), you confirm that you have read, understood, and agreed to be bound by these Terms & User Agreement and our Privacy Policy. If you do not agree, please discontinue use of the App.',
  ),
  _LegalSection(
    '2. Independent Review Tool — No PRC / DepEd / CHED Affiliation',
    'Daisies & Drills: Bloom LPT is an independent educational review companion built for Filipino aspiring Licensed Professional Teachers (LPTs). It is NOT affiliated with, endorsed by, or officially connected to the Professional Regulation Commission (PRC), the Board for Professional Teachers (BPT), DepEd, or CHED. Practice scores, readiness indicators, and diagnostic results are study estimates only and do NOT guarantee passing the official Licensure Examination for Teachers (LET / BLEPT).',
  ),
  _LegalSection(
    '3. Account Security & Single-Device Policy',
    'Your account is personal and non-transferable. You are responsible for keeping your password confidential and for all activity under your account. To protect learning progress and prevent unauthorized account sharing, Bloom LPT enforces a Single Active Device Policy: signing in on a new device automatically signs out previous sessions.',
  ),
  _LegalSection(
    '4. Personal Study License & Intellectual Property',
    'All original practice questions, rationales, 4-step guided lessons, flashcards, mnemonics, illustrations, and software code in Bloom LPT are protected intellectual property. We grant you a limited, revocable, personal, non-commercial license to study using the App. You may not copy, scrape, redistribute, resell, or publicly repost our question bank or lessons without written permission.',
  ),
  _LegalSection(
    '5. Bloom Community Code of Conduct',
    'Verified learners may post mnemonics, study tips, and questions in Bloom Community. You strictly agree NOT to:\n'
        '• Post, request, or share actual or leaked PRC board examination questions.\n'
        '• Post spam, advertisements, hate speech, harassment, or offensive content.\n'
        '• Impersonate PRC officials, instructors, or other learners.\n'
        'We reserve the right to remove violating content and temporarily suspend or permanently ban offending accounts without prior notice.',
  ),
  _LegalSection(
    '6. Offline Mode, Availability & Updates',
    'Core drills and lessons are designed to work offline and sync automatically when internet returns. However, cloud sync, Bloom Community, and CMS updates depend on network availability. We may update question banks, features, or these Terms at any time to stay aligned with PRC Enhanced TOS guidelines.',
  ),
  _LegalSection(
    '7. Limitation of Liability & Governing Law',
    'The App is provided "as is" for educational practice without warranties of any kind. To the fullest extent permitted by law, Daisies & Drills: Bloom LPT shall not be liable for examination outcomes, indirect damages, or data loss caused by device failure. These Terms are governed by the laws of the Republic of the Philippines.',
  ),
];

const List<_LegalSection> _privacySections = [
  _LegalSection(
    '1. Commitment Under the Philippine Data Privacy Act (RA 10173)',
    'Daisies & Drills: Bloom LPT respects your personal data in accordance with the Data Privacy Act of 2012 (Republic Act No. 10173). This Privacy Policy explains what information we collect, how it is stored on your device and in Supabase, and how you control it.',
  ),
  _LegalSection(
    '2. Information We Collect',
    '• Account Information: Email address, display name, and encrypted authentication credentials managed securely by Supabase Auth (we never store plain-text passwords).\n'
        '• Study Profile & Progress: Selected PRC degree/track, major/specialization, target exam date, daily study goal, quiz history, SM-2 spaced repetition states, lesson progress, personal study notes, featured achievements, and bio.\n'
        '• Optional Media & Community: Profile/cover photos you choose to upload (stored in Supabase Storage) and posts, comments, likes, or question reports you submit in Bloom Community.',
  ),
  _LegalSection(
    '3. What Stays Only on Your Device',
    'Display preferences (Dark Mode, Text Size, Reduced Motion, EN/FIL language), daily reminder time, Android Home Widget settings, in-progress quiz drafts, and offline question caches stay locally on your phone. Signing out wipes local account study data so another user on the same device cannot access it.',
  ),
  _LegalSection(
    '4. How We Use Your Data',
    'We use your information strictly to personalize your LET study plan, sync your progress across devices, display your chosen name and top badges in Bloom Community, moderate reported content, and improve question accuracy. We do NOT sell or rent your personal data to third-party advertisers.',
  ),
  _LegalSection(
    '5. Security & Row-Level Protection',
    'All cloud traffic is encrypted over HTTPS/TLS. Database tables enforce strict Postgres Row-Level Security (RLS) so only you can read or modify your private study progress, notes, and profile media, while authorized administrators can moderate reported content and maintain question quality.',
  ),
  _LegalSection(
    '6. Your Rights & Account Deletion',
    'Under RA 10173, you have the right to access, correct, or request deletion of your personal data. You can update your name, email, password, bio, and photos directly inside Settings → Account Center & Profile, reset your study progress anytime, or request permanent account deletion via our support channel listed on daisiesanddrills.vercel.app.',
  ),
];
