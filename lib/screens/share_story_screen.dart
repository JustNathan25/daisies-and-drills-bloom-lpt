import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';

enum _StoryVibe { espresso, sunflower, paper }

/// Official Google Stitch "Share Story (New-Gen Modern)" — Story Card Studio.
/// Supports 3 live themes (Dark Espresso, Sunflower, Paper), Copy Link, Share
/// summary caption, and 1-tap Post to Profile Activity feed.
class ShareStoryScreen extends StatefulWidget {
  const ShareStoryScreen({
    super.key,
    required this.appState,
    required this.drillLabel,
    required this.subtitle,
    required this.scorePercent,
    required this.correctCount,
    required this.totalItems,
  });

  final BloomAppState appState;
  final String drillLabel;
  final String subtitle;
  final int scorePercent;
  final int correctCount;
  final int totalItems;

  @override
  State<ShareStoryScreen> createState() => _ShareStoryScreenState();
}

class _ShareStoryScreenState extends State<ShareStoryScreen> {
  static const String _downloadUrl =
      'https://github.com/JustNathan25/daisies-and-drills-bloom-lpt/releases';

  _StoryVibe _vibe = _StoryVibe.espresso;
  bool _copiedLink = false;
  bool _postedToProfile = false;

  void _cycleVibe() {
    setState(() {
      final values = _StoryVibe.values;
      _vibe = values[(_vibe.index + 1) % values.length];
    });
  }

  String get _vibeLabel => switch (_vibe) {
        _StoryVibe.espresso => 'Dark Espresso',
        _StoryVibe.sunflower => 'Sunflower',
        _StoryVibe.paper => 'Paper',
      };

  Future<void> _copyShareCaption() async {
    final name = widget.appState.learnerName;
    final track = widget.appState.trackSummary;
    final caption =
        'Daisies & Drills: Bloom LPT 2027\n'
        '$name • $track\n'
        '${widget.drillLabel}: ${widget.scorePercent}% (${widget.correctCount}/${widget.totalItems})\n'
        '${widget.appState.streakDays}-day streak — Blooming one drill at a time!\n'
        '$_downloadUrl';
    await Clipboard.setData(ClipboardData(text: caption));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Story caption copied! Screenshot your card & paste to IG/FB Story.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(const ClipboardData(text: _downloadUrl));
    if (!mounted) return;
    setState(() => _copiedLink = true);
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _copiedLink = false);
    });
  }

  Future<void> _postToProfile() async {
    if (_postedToProfile) return;
    await widget.appState.addProfileActivityPost(
      quizTitle: widget.drillLabel,
      subtitle: widget.subtitle,
      scorePercent: widget.scorePercent,
      correctCount: widget.correctCount,
      totalItems: widget.totalItems,
      caption: 'Completed my PRC 2027 warm-up drill on Bloom LPT!',
    );
    if (!mounted) return;
    setState(() => _postedToProfile = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Posted to your Profile Activity feed!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final passed = widget.scorePercent >= 75;
    final streak = widget.appState.streakDays < 1 ? 1 : widget.appState.streakDays;

    // Vibe color palette matching Stitch "Share Story (New-Gen Modern)"
    final Color cardBg;
    final Color brandColor;
    final Color subAccentColor;
    final Color badgeBg;
    final Color badgeFg;
    final Color heroBg;
    final Color heroTitleColor;
    final Color heroBodyColor;
    final Color miniBg;
    final Color miniBorder;
    final Color miniLabelColor;
    final Color miniValColor;
    final Color stickerBg;
    final Color stickerFg;
    final Color orbColor;

    switch (_vibe) {
      case _StoryVibe.espresso:
        cardBg = BloomColors.secondary;
        brandColor = BloomColors.onSecondary;
        subAccentColor = BloomColors.primary;
        badgeBg = BloomColors.primary;
        badgeFg = BloomColors.onPrimary;
        heroBg = BloomColors.primary;
        heroTitleColor = BloomColors.secondary;
        heroBodyColor = BloomColors.onPrimary;
        miniBg = Colors.white.withValues(alpha: 0.10);
        miniBorder = Colors.white.withValues(alpha: 0.22);
        miniLabelColor = BloomColors.primary;
        miniValColor = Colors.white;
        stickerBg = Colors.white;
        stickerFg = BloomColors.secondary;
        orbColor = BloomColors.primary.withValues(alpha: 0.18);
      case _StoryVibe.sunflower:
        cardBg = BloomColors.primary;
        brandColor = BloomColors.secondary;
        subAccentColor = BloomColors.onPrimaryContainer;
        badgeBg = BloomColors.secondary;
        badgeFg = Colors.white;
        heroBg = Colors.white;
        heroTitleColor = BloomColors.secondary;
        heroBodyColor = BloomColors.onSurfaceVariant;
        miniBg = BloomColors.primaryContainer;
        miniBorder = BloomColors.outlineVariant;
        miniLabelColor = BloomColors.onPrimaryContainer;
        miniValColor = BloomColors.secondary;
        stickerBg = BloomColors.secondary;
        stickerFg = Colors.white;
        orbColor = Colors.white.withValues(alpha: 0.26);
      case _StoryVibe.paper:
        cardBg = Colors.white;
        brandColor = BloomColors.secondary;
        subAccentColor = BloomColors.onSurfaceVariant;
        badgeBg = BloomColors.primary;
        badgeFg = BloomColors.onPrimary;
        heroBg = BloomColors.primary;
        heroTitleColor = BloomColors.secondary;
        heroBodyColor = BloomColors.onPrimary;
        miniBg = BloomColors.surfaceContainerLow;
        miniBorder = BloomColors.outlineVariant;
        miniLabelColor = BloomColors.onSurfaceVariant;
        miniValColor = BloomColors.secondary;
        stickerBg = BloomColors.secondary;
        stickerFg = Colors.white;
        orbColor = BloomColors.primaryContainer.withValues(alpha: 0.65);
    }

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                // Minimal Floating Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    BloomSpacing.pageMargin,
                    BloomSpacing.md,
                    BloomSpacing.pageMargin,
                    BloomSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: cs.surfaceContainerLowest,
                          side: BorderSide(color: cs.outlineVariant),
                          minimumSize: const Size(40, 40),
                        ),
                        icon: Icon(Icons.close_rounded, color: cs.secondary),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius:
                              BorderRadius.circular(BloomRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: cs.secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Story Card Studio',
                              style: BloomTypography.labelMd(
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _cycleVibe,
                        tooltip: 'Switch template',
                        style: IconButton.styleFrom(
                          backgroundColor: cs.surfaceContainerLowest,
                          side: BorderSide(color: cs.outlineVariant),
                          minimumSize: const Size(40, 40),
                        ),
                        icon: Icon(Icons.palette_outlined, color: cs.secondary),
                      ),
                    ],
                  ),
                ),

                // Main Studio Scroll Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      BloomSpacing.pageMargin,
                      BloomSpacing.sm,
                      BloomSpacing.pageMargin,
                      BloomSpacing.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Gen-Z Bento / Wrapped Story Card
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 316),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.xl),
                                border: Border.all(color: cs.outlineVariant),
                                boxShadow: [
                                  BoxShadow(
                                    color: BloomColors.secondary
                                        .withValues(alpha: 0.18),
                                    blurRadius: 30,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(BloomRadius.xl),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: -42,
                                      right: -42,
                                      child: Container(
                                        width: 148,
                                        height: 148,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: orbColor,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 52,
                                      left: -36,
                                      child: Container(
                                        width: 108,
                                        height: 108,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: orbColor,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(
                                        BloomSpacing.lg,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          // Top Meta Strip
                                          Row(
                                            children: [
                                              Container(
                                                width: 36,
                                                height: 36,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: BloomColors.primary,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: ClipOval(
                                                  child: Image.asset(
                                                    'assets/images/app_logo.jpg',
                                                    fit: BoxFit.cover,
                                                    cacheWidth: 96,
                                                    cacheHeight: 96,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'BLOOM LPT',
                                                      style: BloomTypography
                                                          .labelLg(
                                                        color: brandColor,
                                                      ).copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                    Text(
                                                      widget.appState
                                                          .learnerName,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: BloomTypography
                                                          .labelSm(
                                                        color: subAccentColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 9,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: badgeBg,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    BloomRadius.full,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.bolt_rounded,
                                                      size: 13,
                                                      color: badgeFg,
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Text(
                                                      'LPT 2027',
                                                      style: BloomTypography
                                                          .labelSm(
                                                        color: badgeFg,
                                                      ).copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: BloomSpacing.md,
                                          ),

                                          // Hero Bento Stat Block
                                          Container(
                                            padding: const EdgeInsets.all(
                                              BloomSpacing.lg,
                                            ),
                                            decoration: BoxDecoration(
                                              color: heroBg,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.xl,
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        widget.drillLabel
                                                            .toUpperCase(),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: BloomTypography
                                                            .labelMd(
                                                          color: heroTitleColor,
                                                        ),
                                                      ),
                                                    ),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: passed
                                                            ? BloomColors
                                                                .success
                                                            : BloomColors
                                                                .secondary,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          BloomRadius.full,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        passed
                                                            ? 'PASSED'
                                                            : 'DONE',
                                                        style: BloomTypography
                                                            .labelSm(
                                                          color: Colors.white,
                                                        ).copyWith(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .baseline,
                                                  textBaseline:
                                                      TextBaseline.alphabetic,
                                                  children: [
                                                    Text(
                                                      '${widget.scorePercent}%',
                                                      style: BloomTypography
                                                          .metricLg(
                                                        color: heroTitleColor,
                                                      ).copyWith(fontSize: 34),
                                                    ),
                                                    Text(
                                                      '${widget.correctCount} / ${widget.totalItems}',
                                                      style: BloomTypography
                                                          .metricMd(
                                                        color: heroTitleColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  widget.subtitle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: BloomTypography.bodyMd(
                                                    color: heroBodyColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(
                                            height: BloomSpacing.sm,
                                          ),

                                          // Two-Column Mini Bento Pills
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  padding: const EdgeInsets.all(
                                                    10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: miniBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      BloomRadius.lg,
                                                    ),
                                                    border: Border.all(
                                                      color: miniBorder,
                                                    ),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'STREAK',
                                                        style: BloomTypography
                                                            .labelSm(
                                                          color: miniLabelColor,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        '$streak ${streak == 1 ? 'Day' : 'Days'}',
                                                        style: BloomTypography
                                                            .metricMd(
                                                          color: miniValColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Container(
                                                  padding: const EdgeInsets.all(
                                                    10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: miniBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      BloomRadius.lg,
                                                    ),
                                                    border: Border.all(
                                                      color: miniBorder,
                                                    ),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'TRACK',
                                                        style: BloomTypography
                                                            .labelSm(
                                                          color: miniLabelColor,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        widget.appState.level ==
                                                                LptLevel
                                                                    .elementary
                                                            ? 'BEEd'
                                                            : widget.appState
                                                                .major,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: BloomTypography
                                                            .metricMd(
                                                          color: miniValColor,
                                                        ).copyWith(
                                                          fontSize: 13.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: BloomSpacing.md,
                                          ),

                                          // Download Sticker Pill
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: stickerBg,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                BloomRadius.full,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.download_rounded,
                                                      size: 16,
                                                      color: stickerFg,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      'Download Bloom LPT',
                                                      style: BloomTypography
                                                          .labelMd(
                                                        color: stickerFg,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Icon(
                                                  Icons.arrow_outward_rounded,
                                                  size: 16,
                                                  color: stickerFg,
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
                            ),
                          ),
                        ),
                        const SizedBox(height: BloomSpacing.lg),

                        // Visual Preset Swatches ("Choose Vibe")
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Choose Vibe',
                              style:
                                  BloomTypography.labelMd(color: cs.secondary),
                            ),
                            Text(
                              _vibeLabel,
                              style: BloomTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: _VibeSwatch(
                                label: 'Espresso',
                                barColor: BloomColors.secondary,
                                dotColor: BloomColors.primary,
                                selected: _vibe == _StoryVibe.espresso,
                                onTap: () => setState(
                                  () => _vibe = _StoryVibe.espresso,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _VibeSwatch(
                                label: 'Sunflower',
                                barColor: BloomColors.primary,
                                dotColor: BloomColors.secondary,
                                selected: _vibe == _StoryVibe.sunflower,
                                onTap: () => setState(
                                  () => _vibe = _StoryVibe.sunflower,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _VibeSwatch(
                                label: 'Paper',
                                barColor: BloomColors.surfaceContainerLow,
                                dotColor: BloomColors.primary,
                                selected: _vibe == _StoryVibe.paper,
                                onTap: () => setState(
                                  () => _vibe = _StoryVibe.paper,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: BloomSpacing.lg),

                        // Share Actions
                        BloomPrimaryButton(
                          label: 'Share to Story',
                          icon: Icons.ios_share_rounded,
                          onPressed: _copyShareCaption,
                        ),
                        const SizedBox(height: BloomSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _copyLink,
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      BloomRadius.md,
                                    ),
                                  ),
                                ),
                                icon: Icon(
                                  _copiedLink
                                      ? Icons.check_rounded
                                      : Icons.link_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  _copiedLink ? 'Copied!' : 'Copy Link',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed:
                                    _postedToProfile ? null : _postToProfile,
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      BloomRadius.md,
                                    ),
                                  ),
                                ),
                                icon: Icon(
                                  _postedToProfile
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.person_pin_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  _postedToProfile
                                      ? 'Posted!'
                                      : 'Post to Profile',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
}

class _VibeSwatch extends StatelessWidget {
  const _VibeSwatch({
    required this.label,
    required this.barColor,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color barColor;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.lg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BloomRadius.lg),
          border: Border.all(
            color: selected ? cs.secondary : cs.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: cs.outlineVariant),
              ),
              alignment: Alignment.centerRight,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: BloomTypography.labelSm(
                color: selected ? cs.secondary : cs.onSurfaceVariant,
              ).copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
