import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/lpt_content_bank.dart';
import '../models/bloom_models.dart';
import '../services/home_widget_bridge.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import '../widgets/bloom_components.dart';
import 'account_settings_screen.dart';
import 'legal_documents_screen.dart';
import 'widget_settings_screen.dart';

/// Official Stitch "Settings Dashboard" — 100% live, persisted, app-wide
/// settings with zero static/placeholder controls.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.appState,
    required this.onExitPreviewToAuth,
    this.onOpenHome,
  });

  final BloomAppState appState;
  final VoidCallback onExitPreviewToAuth;
  final VoidCallback? onOpenHome;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  static const String _appVersion = '1.0.0';
  static const String _releasesApiUrl =
      'https://api.github.com/repos/JustNathan25/daisies-and-drills-bloom-lpt/releases/latest';
  static const String _releasesPageUrl =
      'https://github.com/JustNathan25/daisies-and-drills-bloom-lpt/releases/latest';

  bool _syncingCloud = false;
  bool _checkingUpdates = false;

  BloomAppState get appState => widget.appState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    appState.refreshNotificationPermissionAndSync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      appState.refreshNotificationPermissionAndSync();
    }
  }

  void _showSnack(String message, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          action: action,
        ),
      );
  }

  String _formatReminderTime(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final minStr = minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    return '$h12:$minStr $period';
  }

  String _targetDateSummary(DateTime? date) {
    if (date == null) {
      return appState.tr(
        'Not set — tap to choose',
        'Hindi pa nakatakda — i-tap para pumili',
      );
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final days = appState.daysUntilExam;
    final dayLabel = days != null ? ' • ${days}d left' : '';
    return '${months[date.month - 1]} ${date.day}, ${date.year}$dayLabel';
  }

  Future<void> _pickExamDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final rawInitial =
        appState.targetExamDate ?? today.add(const Duration(days: 60));
    final initial = rawInitial.isBefore(today) ? today : rawInitial;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      await appState.updateProfile(targetExamDate: picked);
      _showSnack(
        appState.tr(
          'Target LPT exam date updated.',
          'Na-update ang target na petsa ng LPT.',
        ),
      );
    }
  }

  Future<void> _openTrackAndMajorSheet() async {
    final cs = Theme.of(context).colorScheme;
    var selectedLevel = appState.level;
    var selectedMajor = appState.major;
    List<String> optionsForLevel(LptLevel lvl) => lvl == LptLevel.elementary
        ? LptContentBank.elementarySpecializations
        : LptContentBank.allSecondarySpecializations;
    if (!optionsForLevel(selectedLevel).contains(selectedMajor)) {
      selectedMajor = optionsForLevel(selectedLevel).first;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  BloomSpacing.xl,
                  BloomSpacing.md,
                  BloomSpacing.xl,
                  BloomSpacing.xl,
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
                      appState.tr(
                        'Education Track & Major',
                        'Kurso at Espesyalisasyon',
                      ),
                      style: BloomTypography.headlineMd(color: cs.secondary),
                    ),
                    const SizedBox(height: BloomSpacing.md),
                    ...LptLevel.values.map((lvl) {
                      final active = selectedLevel == lvl;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                          onTap: () => setSheetState(() {
                            selectedLevel = lvl;
                            final opts = optionsForLevel(lvl);
                            if (!opts.contains(selectedMajor)) {
                              selectedMajor = opts.first;
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(BloomSpacing.md),
                            decoration: BoxDecoration(
                              color: active
                                  ? cs.primaryContainer
                                  : cs.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(BloomRadius.md),
                              border: Border.all(
                                color: active
                                    ? BloomColors.primary
                                    : cs.outlineVariant,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  active
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  size: 20,
                                  color: cs.secondary,
                                ),
                                const SizedBox(width: BloomSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lvl.label,
                                        style: BloomTypography.titleMd(
                                          color: cs.onSurface,
                                        ),
                                      ),
                                      Text(
                                        lvl.weightSummary,
                                        style: BloomTypography.labelSm(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: BloomSpacing.sm),
                    Text(
                      selectedLevel == LptLevel.elementary
                          ? 'Elementary Pathway / Specialization'
                          : 'Area of Specialization (Major)',
                      style: BloomTypography.labelMd(color: cs.secondary),
                    ),
                    const SizedBox(height: BloomSpacing.xs),
                    DropdownButtonFormField<String>(
                      key: ValueKey('track_major_${selectedLevel.name}'),
                      initialValue: optionsForLevel(selectedLevel)
                              .contains(selectedMajor)
                          ? selectedMajor
                          : optionsForLevel(selectedLevel).first,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: cs.surfaceContainerLowest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(BloomRadius.md),
                          borderSide: BorderSide(color: cs.outlineVariant),
                        ),
                      ),
                      items: optionsForLevel(selectedLevel)
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                m,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedMajor = val);
                        }
                      },
                    ),
                    const SizedBox(height: BloomSpacing.lg),
                    BloomPrimaryButton(
                      label: appState.tr('Save Changes', 'I-save'),
                      icon: Icons.check_rounded,
                      onPressed: () async {
                        await appState.updateProfile(
                          level: selectedLevel,
                          major: selectedMajor,
                        );
                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        _showSnack(
                          appState.tr(
                            'Track & specialization updated.',
                            'Na-update ang kurso at espesyalisasyon.',
                          ),
                        );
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

  Future<void> _requestOrOpenNotificationPermission() async {
    final status = await appState.refreshNotificationPermissionAndSync();
    if (!mounted) return;

    if (status.requiresSystemSettings) {
      await HomeWidgetBridge.openNotificationSettings();
      return;
    }

    if (status.canRequestRuntime) {
      final updated = await appState.requestNotificationPermissionExplicitly();
      if (!mounted) return;
      if (updated.isGranted) {
        // Resume previously enabled daily reminder if the user had it ON;
        // never auto-enable if the user had it OFF.
        await appState.refreshNotificationPermissionAndSync();
        _showSnack(
          appState.studyRemindersEnabled
              ? appState.tr(
                  'Notifications allowed. Your daily study reminder has resumed.',
                  'Pinayagan ang mga notification. Bumalik na ang iyong pang-araw-araw na paalala.',
                )
              : appState.tr(
                  'Notifications allowed. Turn on Daily Study Reminder below when ready.',
                  'Pinayagan ang mga notification. I-on ang Daily Study Reminder sa ibaba kung nais mo.',
                ),
        );
      } else if (updated.requiresSystemSettings) {
        _showSnack(
          appState.tr(
            'Notifications are off in Android Settings.',
            'Naka-off ang mga notification sa Android Settings.',
          ),
          action: SnackBarAction(
            label: 'Open Android Settings',
            onPressed: () => HomeWidgetBridge.openNotificationSettings(),
          ),
        );
      } else {
        _showSnack(
          appState.tr(
            'Notification permission was not granted.',
            'Hindi pinayagan ang notification permission.',
          ),
        );
      }
    }
  }

  Future<void> _toggleReminder(bool enabled) async {
    if (!enabled) {
      await appState.setStudyRemindersEnabled(false);
      _showSnack(
        appState.tr(
          'Daily reminder turned off.',
          'Naka-off na ang pang-araw-araw na paalala.',
        ),
      );
      return;
    }

    final current = await appState.refreshNotificationPermissionAndSync();
    if (!mounted) return;

    if (current.requiresSystemSettings) {
      _showSnack(
        appState.tr(
          'Notifications are off in Android Settings. Enable them there to receive daily reminders.',
          'Naka-off ang mga notification sa Android Settings. I-enable ito roon para makatanggap ng paalala.',
        ),
        action: SnackBarAction(
          label: 'Open Settings',
          onPressed: () => HomeWidgetBridge.openNotificationSettings(),
        ),
      );
      return;
    }

    if (current.canRequestRuntime) {
      final updated = await appState.requestNotificationPermissionExplicitly();
      if (!mounted) return;
      if (!updated.isGranted) {
        _showSnack(
          updated.requiresSystemSettings
              ? appState.tr(
                  'Allow notifications in Android Settings to enable daily reminders.',
                  'Payagan ang mga notification sa Android Settings para gumana ang pang-araw-araw na paalala.',
                )
              : appState.tr(
                  'Notification permission is needed before scheduling a daily reminder.',
                  'Kailangan ng pahintulot sa notification bago magtakda ng pang-araw-araw na paalala.',
                ),
          action: updated.requiresSystemSettings
              ? SnackBarAction(
                  label: 'Open Settings',
                  onPressed: () => HomeWidgetBridge.openNotificationSettings(),
                )
              : null,
        );
        return;
      }
    }

    await appState.setStudyRemindersEnabled(true);
    _showSnack(
      appState.tr(
        'Daily reminder set for your preferred time (${_formatReminderTime(appState.studyReminderHour, appState.studyReminderMinute)}).',
        'Nakatakda ang paalala sa napiling oras (${_formatReminderTime(appState.studyReminderHour, appState.studyReminderMinute)}).',
      ),
    );
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: appState.studyReminderHour,
        minute: appState.studyReminderMinute,
      ),
    );
    if (picked != null) {
      await appState.setStudyReminderTime(picked.hour, picked.minute);
      if (!mounted) return;
      _showSnack(
        appState.isDailyReminderPausedBySystem
            ? appState.tr(
                'Preferred time saved (${_formatReminderTime(picked.hour, picked.minute)}). Turn on notifications in Android Settings to resume.',
                'Na-save ang napiling oras (${_formatReminderTime(picked.hour, picked.minute)}). I-on ang notifications sa Android Settings para magpatuloy.',
              )
            : appState.tr(
                'Preferred reminder time updated to ${_formatReminderTime(picked.hour, picked.minute)}.',
                'Inilipat ang napiling oras ng paalala sa ${_formatReminderTime(picked.hour, picked.minute)}.',
              ),
      );
    }
  }

  Future<void> _sendTestNotification() async {
    if (!appState.notificationPermissionStatus.isGranted) {
      _showSnack(
        appState.tr(
          'Allow notifications first to send a test pop-up.',
          'Payagan muna ang mga notification bago magpadala ng test pop-up.',
        ),
      );
      return;
    }
    final ok = await HomeWidgetBridge.sendTestNotification();
    _showSnack(
      ok
          ? appState.tr(
              'Test pop-up notification sent!',
              'Naipadala na ang test notification!',
            )
          : appState.tr(
              'Could not send test notification right now.',
              'Hindi naipadala ang test notification sa ngayon.',
            ),
    );
  }

  Future<void> _triggerCloudSync() async {
    if (_syncingCloud) return;
    if (!appState.isSignedIn) {
      _showSnack(
        appState.tr(
          'Sign in with a verified account to enable cloud sync.',
          'Mag-sign in gamit ang beripikadong account para ma-enable ang cloud sync.',
        ),
      );
      return;
    }
    setState(() => _syncingCloud = true);
    try {
      await appState.syncWithCloud();
      if (!mounted) return;
      _showSnack(
        appState.hasPendingSync
            ? appState.tr(
                'Offline — progress saved locally and will sync when online.',
                'Offline — naka-save sa device at awtomatikong magsi-sync kapag online na.',
              )
            : appState.tr(
                'Cloud sync complete!',
                'Tapos na ang cloud sync!',
              ),
      );
    } catch (_) {
      _showSnack(
        appState.tr(
          'Could not reach server. Progress is safe locally.',
          'Hindi makakonekta sa server. Ligtas ang progreso sa device.',
        ),
      );
    } finally {
      if (mounted) setState(() => _syncingCloud = false);
    }
  }

  int _compareSemver(String a, String b) {
    final pa = a
        .replaceFirst(RegExp(r'^v'), '')
        .split('-')
        .first
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final pb = b
        .replaceFirst(RegExp(r'^v'), '')
        .split('-')
        .first
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    for (var i = 0; i < 3; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  Future<void> _checkForUpdates() async {
    if (_checkingUpdates) return;
    setState(() => _checkingUpdates = true);
    try {
      if (kIsWeb) {
        _showSnack('You are running the latest web build (v$_appVersion).');
        return;
      }
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6);
      try {
        final req = await client.getUrl(Uri.parse(_releasesApiUrl));
        req.headers.set('User-Agent', 'BloomLPT/$_appVersion');
        req.headers.set('Accept', 'application/vnd.github+json');
        final res = await req.close().timeout(const Duration(seconds: 8));
        final body = await res.transform(utf8.decoder).join();
        if (res.statusCode == 404) {
          _showSnack(
            appState.tr(
              'You are on the latest version (v$_appVersion).',
              'Nasa pinakabagong bersyon ka na (v$_appVersion).',
            ),
          );
          return;
        }
        if (res.statusCode != 200) {
          _showSnack(
            appState.tr(
              'Could not check for updates right now.',
              'Hindi matingnan ang mga update sa ngayon.',
            ),
          );
          return;
        }
        final data = jsonDecode(body) as Map<String, dynamic>;
        final latestTag = (data['tag_name'] as String? ?? _appVersion).trim();
        final notes = (data['body'] as String? ?? '').trim();
        String downloadUrl =
            (data['html_url'] as String?) ?? _releasesPageUrl;
        final assets = data['assets'] as List? ?? const [];
        for (final item in assets) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] as String? ?? '').toLowerCase();
            final url = item['browser_download_url'] as String?;
            if (name.endsWith('.apk') && url != null && url.isNotEmpty) {
              downloadUrl = url;
              break;
            }
          }
        }
        if (!mounted) return;
        if (_compareSemver(latestTag, _appVersion) > 0) {
          await _showUpdateAvailableDialog(
            latestTag: latestTag,
            notes: notes,
            downloadUrl: downloadUrl,
          );
        } else {
          _showSnack(
            appState.tr(
              'You are up to date (v$_appVersion)!',
              'Up to date na ang iyong app (v$_appVersion)!',
            ),
          );
        }
      } finally {
        client.close();
      }
    } catch (_) {
      _showSnack(
        appState.tr(
          'Unable to check updates offline.',
          'Hindi matingnan ang update habang offline.',
        ),
      );
    } finally {
      if (mounted) setState(() => _checkingUpdates = false);
    }
  }

  Future<void> _showUpdateAvailableDialog({
    required String latestTag,
    required String notes,
    required String downloadUrl,
  }) async {
    final cs = Theme.of(context).colorScheme;
    final launch = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text(
          'Update Available ($latestTag)',
          style: BloomTypography.titleLg(color: cs.secondary),
        ),
        content: Text(
          notes.isNotEmpty
              ? notes
              : 'A newer version of Daisies & Drills: Bloom LPT is ready to download. Your progress and login will stay intact.',
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: BloomColors.onPrimary,
            ),
            child: const Text('Download Update'),
          ),
        ],
      ),
    );
    if (launch == true) {
      final uri = Uri.parse(downloadUrl);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _handleLogOut() async {
    if (appState.isPreviewMode) {
      widget.onExitPreviewToAuth();
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
      return;
    }
    final cs = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: cs.surface,
        title: Text(
          appState.tr('Log Out?', 'Mag-log Out?'),
          style: BloomTypography.titleLg(color: cs.onSurface),
        ),
        content: Text(
          (appState.hasPendingSync || appState.isOffline)
              ? appState.tr(
                  'You have unsynced offline study progress on this device. Logging out now will permanently clear unsynced local changes. Continue?',
                  'Mayroon kang hindi pa naka-sync na offline study progress sa device na ito. Mabubura ang mga hindi pa naka-sync kung magla-log out ka ngayon. Magpatuloy?',
                )
              : appState.tr(
                  'Are you sure you want to log out of Bloom LPT?',
                  'Sigurado ka bang gusto mong mag-log out sa Bloom LPT?',
                ),
          style: BloomTypography.bodyMd(color: cs.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(appState.tr('Cancel', 'Kanselahin')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(
              appState.tr('Log Out', 'Mag-log Out'),
              style: TextStyle(color: cs.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.signOut();
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  Widget _buildNotificationsSection(ColorScheme cs) {
    final status = appState.notificationPermissionStatus;
    final pausedBySystem = appState.isDailyReminderPausedBySystem;
    final formattedTime = _formatReminderTime(
      appState.studyReminderHour,
      appState.studyReminderMinute,
    );

    final String permissionSubtitle;
    final String permissionBadge;
    final Color badgeBg;
    final Color badgeFg;

    if (pausedBySystem) {
      permissionSubtitle = 'Paused — Notifications Off in Android Settings';
      permissionBadge = 'Paused';
      badgeBg = cs.errorContainer;
      badgeFg = cs.onErrorContainer;
    } else if (status.isGranted) {
      permissionSubtitle = appState.tr(
        'Allowed — Android can deliver reminders you turn on below',
        'Pinayagan — maaaring magpadala ng paalala ang Android',
      );
      permissionBadge = appState.tr('Allowed', 'Pinayagan');
      badgeBg = BloomColors.successContainer;
      badgeFg = BloomColors.onSuccessContainer;
    } else if (status.requiresSystemSettings) {
      permissionSubtitle = appState.tr(
        'Blocked in Android Settings — open device settings to enable',
        'Naka-block sa Android Settings — buksan ang settings ng device para i-enable',
      );
      permissionBadge = appState.tr('Blocked', 'Naka-off');
      badgeBg = cs.errorContainer;
      badgeFg = cs.onErrorContainer;
    } else if (status == NotificationPermissionStatus.unsupported) {
      permissionSubtitle = appState.tr(
        'Android device notification permission',
        'Pahintulot sa notification sa Android device',
      );
      permissionBadge = 'Android';
      badgeBg = cs.surfaceContainerHigh;
      badgeFg = cs.onSurfaceVariant;
    } else {
      permissionSubtitle = appState.tr(
        'Not yet enabled — allow notifications to receive study reminders',
        'Hindi pa naka-on — payagan ang mga notification para makatanggap ng paalala',
      );
      permissionBadge = appState.tr('Not Allowed', 'Naka-off');
      badgeBg = cs.primaryContainer;
      badgeFg = cs.onPrimaryContainer;
    }

    final String reminderSubtitle;
    if (pausedBySystem) {
      reminderSubtitle =
          'Paused — Notifications Off in Android Settings ($formattedTime saved)';
    } else if (appState.studyRemindersEnabled) {
      reminderSubtitle = appState.tr(
        'Preferred time: $formattedTime (actual delivery may vary with Android battery optimization)',
        'Napiling oras: $formattedTime (maaaring magbago ang aktwal na oras dahil sa battery optimization ng Android)',
      );
    } else {
      reminderSubtitle = appState.tr(
        'Off — turn on for a gentle daily review reminder',
        'Naka-off — i-on para sa pang-araw-araw na paalala',
      );
    }

    return BloomCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(BloomSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SettingsIconBox(
                      icon: Icons.verified_user_outlined,
                    ),
                    const SizedBox(width: BloomSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  appState.tr(
                                    'Android Notification Permission',
                                    'Pahintulot sa Notification',
                                  ),
                                  style: BloomTypography.titleMd(
                                    color: cs.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: BloomSpacing.xs),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.full),
                                ),
                                child: Text(
                                  permissionBadge,
                                  style: BloomTypography.labelSm(color: badgeFg)
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            permissionSubtitle,
                            style: BloomTypography.bodyMd(
                              color: pausedBySystem
                                  ? cs.error
                                  : cs.onSurfaceVariant,
                            ).copyWith(
                              fontSize: 12.5,
                              fontWeight: pausedBySystem
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                          if (status.canRequestRuntime ||
                              status.requiresSystemSettings ||
                              pausedBySystem) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (status.canRequestRuntime)
                                  _TinyActionPill(
                                    icon: Icons.notifications_active_outlined,
                                    label: appState.tr('Allow', 'Payagan'),
                                    onTap: _requestOrOpenNotificationPermission,
                                  ),
                                if (status.requiresSystemSettings ||
                                    pausedBySystem)
                                  _TinyActionPill(
                                    icon: Icons.settings_outlined,
                                    label: 'Open Android Settings',
                                    onTap: () {
                                      HomeWidgetBridge
                                          .openNotificationSettings();
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _SettingsSwitchRow(
            icon: Icons.notifications_active_outlined,
            title: appState.tr(
              'Daily Study Reminder',
              'Pang-araw-araw na Paalala',
            ),
            subtitle: reminderSubtitle,
            value: appState.studyRemindersEnabled,
            onChanged: _toggleReminder,
            extraChild: status.isGranted
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _TinyActionPill(
                          icon: Icons.notifications_outlined,
                          label: appState.tr(
                            'Send Test Pop-up',
                            'Subukan',
                          ),
                          onTap: _sendTestNotification,
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          const Divider(height: 1),
          _SettingsNavRow(
            icon: Icons.schedule_rounded,
            title: appState.tr(
              'Preferred Reminder Time',
              'Napiling Oras ng Paalala',
            ),
            subtitle: appState.tr(
              '$formattedTime • Delivery may be affected by Android background & battery settings',
              '$formattedTime • Maaaring maapektuhan ng background at battery settings ng Android',
            ),
            onTap: _pickReminderTime,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final headerFg = BloomLivelyHeader.foregroundColor(context);
        final headerSubFg = BloomLivelyHeader.subtitleColor(context);
        final emailDisplay = appState.userEmail ??
            appState.pendingVerificationEmail ??
            appState.tr('Local study session', 'Lokal na study session');

        return Scaffold(
          backgroundColor: cs.surface,
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: BloomSpacing.section),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BloomLivelyHeader(
                  topPadding: BloomSpacing.sm,
                  bottomPadding: BloomSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (Navigator.of(context).canPop())
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: cs.surfaceContainerLowest,
                              ),
                              icon: Icon(
                                Icons.arrow_back,
                                size: 19,
                                color: cs.secondary,
                              ),
                            ),
                          const Spacer(),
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
                              'Bloom LPT v$_appVersion',
                              style: BloomTypography.labelSm(
                                color: cs.onPrimaryContainer,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: BloomSpacing.sm),
                      Text(
                        appState.tr('Settings', 'Mga Setting'),
                        style: BloomTypography.displayLgMobile(color: headerFg),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        appState.tr(
                          'Customize your PRC LET plan, study preferences, and widgets.',
                          'I-customize ang iyong plano sa pag-aaral, tema, at mga widget.',
                        ),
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
                          // 1. Exam & Study Setup
                          _SettingsSectionTitle(
                            title: appState.tr(
                              'Exam & Study Setup',
                              'Plano sa LPT',
                            ),
                          ),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SettingsNavRow(
                                  icon: Icons.school_outlined,
                                  title: appState.tr(
                                    'Education Track & Major',
                                    'Kurso at Espesyalisasyon',
                                  ),
                                  subtitle: appState.trackSummary,
                                  onTap: _openTrackAndMajorSheet,
                                ),
                                const Divider(height: 1),
                                _SettingsNavRow(
                                  icon: Icons.event_outlined,
                                  title: appState.tr(
                                    'Target LPT Schedule',
                                    'Target na Petsa ng LPT',
                                  ),
                                  subtitle: _targetDateSummary(
                                    appState.targetExamDate,
                                  ),
                                  onTap: _pickExamDate,
                                ),
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.all(BloomSpacing.md),
                                  child: Row(
                                    children: [
                                      _SettingsIconBox(
                                        icon: Icons.track_changes_rounded,
                                      ),
                                      const SizedBox(width: BloomSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              appState.tr(
                                                'Daily Drill Goal',
                                                'Target na Tanong/Araw',
                                              ),
                                              style: BloomTypography.titleMd(
                                                color: cs.onSurface,
                                              ),
                                            ),
                                            Text(
                                              appState.tr(
                                                'Questions per day',
                                                'Bilang ng tanong bawat araw',
                                              ),
                                              style: BloomTypography.bodyMd(
                                                color: cs.onSurfaceVariant,
                                              ).copyWith(fontSize: 12.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            tooltip: 'Decrease goal',
                                            onPressed:
                                                appState.dailyQuestionGoal <= 5
                                                    ? null
                                                    : () => appState
                                                        .setDailyQuestionGoal(
                                                          appState
                                                                  .dailyQuestionGoal -
                                                              5,
                                                        ),
                                            visualDensity: VisualDensity.compact,
                                            constraints: const BoxConstraints(
                                              minWidth: 32,
                                              minHeight: 32,
                                            ),
                                            padding: EdgeInsets.zero,
                                            style: IconButton.styleFrom(
                                              backgroundColor:
                                                  cs.surfaceContainer,
                                            ),
                                            icon: Icon(
                                              Icons.remove,
                                              size: 16,
                                              color: cs.secondary,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 38,
                                            child: Text(
                                              '${appState.dailyQuestionGoal}',
                                              textAlign: TextAlign.center,
                                              style: BloomTypography.metricMd(
                                                color: cs.secondary,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Increase goal',
                                            onPressed:
                                                appState.dailyQuestionGoal >=
                                                        100
                                                    ? null
                                                    : () => appState
                                                        .setDailyQuestionGoal(
                                                          appState
                                                                  .dailyQuestionGoal +
                                                              5,
                                                        ),
                                            visualDensity: VisualDensity.compact,
                                            constraints: const BoxConstraints(
                                              minWidth: 32,
                                              minHeight: 32,
                                            ),
                                            padding: EdgeInsets.zero,
                                            style: IconButton.styleFrom(
                                              backgroundColor:
                                                  BloomColors.primary,
                                            ),
                                            icon: const Icon(
                                              Icons.add,
                                              size: 16,
                                              color: BloomColors.onPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // 2. Notifications & Study Reminders
                          _SettingsSectionTitle(
                            title: appState.tr(
                              'Notifications & Study Reminders',
                              'Mga Notification at Paalala',
                            ),
                          ),
                          _buildNotificationsSection(cs),

                          const SizedBox(height: BloomSpacing.lg),

                          // 3. Quiz & Home Widget
                          _SettingsSectionTitle(
                            title: appState.tr(
                              'Quiz & Home Widget',
                              'Quiz at Home Widget',
                            ),
                          ),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SettingsSwitchRow(
                                  icon: Icons.lightbulb_outline_rounded,
                                  title: appState.tr(
                                    'Instant Answer Rationale',
                                    'Agarang Paliwanag sa Sagot',
                                  ),
                                  subtitle: appState.tr(
                                    'Show explanation after each practice item',
                                    'Ipakita ang paliwanag pagkatapos sumagot',
                                  ),
                                  value: appState.defaultInstantFeedback,
                                  onChanged: appState.setDefaultInstantFeedback,
                                ),
                                const Divider(height: 1),
                                _SettingsNavRow(
                                  icon: Icons.widgets_outlined,
                                  title: appState.tr(
                                    'Home & Lock Screen Widgets',
                                    'Mga Widget sa Home at Lock Screen',
                                  ),
                                  subtitle: appState.tr(
                                    'Configure Today\'s Mini Drill & Motivation quotes',
                                    'I-setup ang Mini Drill at Motivation widget',
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => HomeWidgetSettingsScreen(
                                          appState: appState,
                                          onOpenApp: widget.onOpenHome,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // 3. Appearance & Accessibility
                          _SettingsSectionTitle(
                            title: appState.tr(
                              'Appearance & Accessibility',
                              'Tema at Accessibility',
                            ),
                          ),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SettingsSwitchRow(
                                  icon: Icons.dark_mode_outlined,
                                  title: appState.tr('Dark Mode', 'Dark Mode'),
                                  subtitle: appState.tr(
                                    'Warm espresso theme for night review',
                                    'Madilim na tema para sa pag-aaral sa gabi',
                                  ),
                                  value: appState.isDarkMode,
                                  onChanged: appState.setDarkMode,
                                ),
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.all(BloomSpacing.md),
                                  child: Row(
                                    children: [
                                      const _SettingsIconBox(
                                        icon: Icons.text_fields_rounded,
                                      ),
                                      const SizedBox(width: BloomSpacing.md),
                                      Expanded(
                                        child: Text(
                                          appState.tr(
                                            'Text Size',
                                            'Laki ng Teksto',
                                          ),
                                          style: BloomTypography.titleMd(
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                      Wrap(
                                        spacing: 6,
                                        children: [
                                          _OptionPill(
                                            label: 'S',
                                            selected: appState.textScale <= 0.95,
                                            onTap: () =>
                                                appState.setTextScale(0.9),
                                          ),
                                          _OptionPill(
                                            label: 'M',
                                            selected: appState.textScale > 0.95 &&
                                                appState.textScale < 1.1,
                                            onTap: () =>
                                                appState.setTextScale(1.0),
                                          ),
                                          _OptionPill(
                                            label: 'L',
                                            selected: appState.textScale >= 1.1,
                                            onTap: () =>
                                                appState.setTextScale(1.15),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.all(BloomSpacing.md),
                                  child: Row(
                                    children: [
                                      const _SettingsIconBox(
                                        icon: Icons.translate_rounded,
                                      ),
                                      const SizedBox(width: BloomSpacing.md),
                                      Expanded(
                                        child: Text(
                                          appState.tr('Language', 'Wika'),
                                          style: BloomTypography.titleMd(
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                      Wrap(
                                        spacing: 6,
                                        children: [
                                          _OptionPill(
                                            label: 'EN',
                                            selected: !appState.isFilipino,
                                            onTap: () =>
                                                appState.setLanguageCode('en'),
                                          ),
                                          _OptionPill(
                                            label: 'FIL',
                                            selected: appState.isFilipino,
                                            onTap: () =>
                                                appState.setLanguageCode('fil'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),
                                _SettingsSwitchRow(
                                  icon: Icons.motion_photos_off_outlined,
                                  title: appState.tr(
                                    'Reduced Motion',
                                    'Bawasan ang Animation',
                                  ),
                                  subtitle: appState.tr(
                                    'Disable transitions for faster low-RAM response',
                                    'I-off ang mga animation para mas mabilis ang app',
                                  ),
                                  value: appState.reducedMotion,
                                  onChanged: appState.setReducedMotion,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // 4. Cloud, Offline & Updates
                          _SettingsSectionTitle(
                            title: appState.tr(
                              'Cloud, Offline & App Updates',
                              'Cloud, Offline at Updates',
                            ),
                          ),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SettingsNavRow(
                                  icon: Icons.cloud_done_outlined,
                                  title: appState.tr(
                                    'Cloud Sync',
                                    'Cloud Sync',
                                  ),
                                  subtitle: !appState.isSignedIn
                                      ? appState.tr(
                                          'Saved locally • Verify email & sign in to sync across devices',
                                          'Naka-save sa device • Mag-sign in para mag-cloud sync',
                                        )
                                      : appState.isOffline
                                          ? appState.tr(
                                              'Offline • Saved locally',
                                              'Offline • Naka-save sa device',
                                            )
                                          : (appState.hasPendingSync
                                              ? appState.tr(
                                                  'Tap to sync pending progress',
                                                  'I-tap para i-sync ang progreso',
                                                )
                                              : appState.tr(
                                                  'All study progress synced',
                                                  'Naka-sync na ang lahat ng iyong progreso',
                                                )),
                                  trailing: _syncingCloud
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: (!appState.isSignedIn ||
                                                    appState.isOffline ||
                                                    appState.hasPendingSync)
                                                ? cs.primaryContainer
                                                : BloomColors.successContainer,
                                            borderRadius: BorderRadius.circular(
                                              BloomRadius.full,
                                            ),
                                          ),
                                          child: Text(
                                            !appState.isSignedIn
                                                ? 'Local'
                                                : appState.isOffline
                                                    ? 'Offline'
                                                    : (appState.hasPendingSync
                                                        ? 'Sync'
                                                        : 'Synced'),
                                            style: BloomTypography.labelSm(
                                              color: (!appState.isSignedIn ||
                                                      appState.isOffline ||
                                                      appState.hasPendingSync)
                                                  ? cs.onPrimaryContainer
                                                  : BloomColors
                                                      .onSuccessContainer,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                  onTap: _triggerCloudSync,
                                ),
                                const Divider(height: 1),
                                _SettingsNavRow(
                                  icon: Icons.system_update_outlined,
                                  title: appState.tr(
                                    'Check for App Updates',
                                    'Tingnan kung may Bagong Update',
                                  ),
                                  subtitle: 'Installed: v$_appVersion',
                                  trailing: _checkingUpdates
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Icon(
                                          Icons.chevron_right,
                                          color: cs.onSurfaceVariant,
                                        ),
                                  onTap: _checkForUpdates,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // 5. Account Center (Facebook-style Personal Details, Email, Password & Security)
                          _SettingsSectionTitle(
                            title: appState.tr('Account', 'Account'),
                          ),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: _SettingsNavRow(
                              icon: Icons.manage_accounts_outlined,
                              title: appState.tr(
                                'Account Center',
                                'Account Center',
                              ),
                              subtitle:
                                  '${appState.learnerName} • $emailDisplay • ${appState.tr('Email, password & security', 'Email, password at seguridad')}',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => AccountSettingsScreen(
                                      appState: appState,
                                      onExitPreviewToAuth:
                                          widget.onExitPreviewToAuth,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // 6. Legal & Policies (Offline-Ready Terms & Privacy Policy)
                          _SettingsSectionTitle(
                            title: appState.tr(
                              'Legal & Policies',
                              'Legal at Patakaran',
                            ),
                          ),
                          BloomCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SettingsNavRow(
                                  icon: Icons.gavel_outlined,
                                  title: appState.tr(
                                    'Terms & User Agreement',
                                    'Mga Tuntunin at Kasunduan',
                                  ),
                                  subtitle: appState.tr(
                                    'PRC non-affiliation, community rules & fair use',
                                    'Patakaran sa paggamit at komunidad',
                                  ),
                                  onTap: () => openLegalDocument(
                                    context,
                                    type: LegalDocType.terms,
                                  ),
                                ),
                                const Divider(height: 1),
                                _SettingsNavRow(
                                  icon: Icons.privacy_tip_outlined,
                                  title: appState.tr(
                                    'Privacy Policy',
                                    'Patakaran sa Privacy',
                                  ),
                                  subtitle: appState.tr(
                                    'RA 10173 data privacy, cloud sync & deletion rights',
                                    'Proteksyon ng iyong datos (RA 10173)',
                                  ),
                                  onTap: () => openLegalDocument(
                                    context,
                                    type: LegalDocType.privacy,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: BloomSpacing.lg),

                          // Destructive Outlined Log Out Button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _handleLogOut,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: cs.surfaceContainerLowest,
                                foregroundColor: cs.error,
                                side: BorderSide(color: cs.outlineVariant),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(BloomRadius.md),
                                ),
                              ),
                              icon: const Icon(Icons.logout, size: 18),
                              label: Text(
                                appState.isPreviewMode
                                    ? appState.tr(
                                        'Exit Preview & Sign In',
                                        'Lumabas sa Preview at Mag-sign In',
                                      )
                                    : appState.tr('Log Out', 'Mag-log Out'),
                                style: BloomTypography.labelLg(color: cs.error),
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
          ),
        );
      },
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: BloomSpacing.sm),
      child: Text(
        title,
        style: BloomTypography.headlineMd(color: cs.secondary),
      ),
    );
  }
}

class _SettingsIconBox extends StatelessWidget {
  const _SettingsIconBox({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(BloomRadius.md),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 19, color: cs.onPrimaryContainer),
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  const _SettingsNavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(BloomSpacing.md),
        child: Row(
          children: [
            _SettingsIconBox(icon: icon),
            const SizedBox(width: BloomSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.titleMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                        .copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BloomSpacing.sm),
            trailing ?? Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.extraChild,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? extraChild;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(BloomSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _SettingsIconBox(icon: icon),
          const SizedBox(width: BloomSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: BloomTypography.titleMd(color: cs.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                      .copyWith(fontSize: 12.5),
                ),
                ?extraChild,
              ],
            ),
          ),
          const SizedBox(width: BloomSpacing.xs),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: BloomColors.primary,
            activeThumbColor: BloomColors.secondary,
          ),
        ],
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? BloomColors.primary : cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(BloomRadius.full),
          border: Border.all(
            color: selected ? BloomColors.primary : cs.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: BloomTypography.labelMd(
            color: selected ? BloomColors.onPrimary : cs.onSurfaceVariant,
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _TinyActionPill extends StatelessWidget {
  const _TinyActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(BloomRadius.full),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: cs.primaryContainer,
          borderRadius: BorderRadius.circular(BloomRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: cs.onPrimaryContainer),
            const SizedBox(width: 4),
            Text(
              label,
              style: BloomTypography.labelSm(color: cs.onPrimaryContainer)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsEditNameDialog extends StatefulWidget {
  const _SettingsEditNameDialog({
    required this.initialName,
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
  });

  final String initialName;
  final String title;
  final String cancelLabel;
  final String saveLabel;

  @override
  State<_SettingsEditNameDialog> createState() =>
      _SettingsEditNameDialogState();
}

class _SettingsEditNameDialogState extends State<_SettingsEditNameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      backgroundColor: cs.surface,
      title: Text(
        widget.title,
        style: BloomTypography.titleLg(color: cs.onSurface),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        inputFormatters: [LengthLimitingTextInputFormatter(36)],
        onSubmitted: (value) => Navigator.pop(context, value),
        decoration: const InputDecoration(hintText: 'e.g., Maria Clara Santos'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          style: ElevatedButton.styleFrom(
            backgroundColor: BloomColors.primary,
            foregroundColor: BloomColors.onPrimary,
          ),
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}
