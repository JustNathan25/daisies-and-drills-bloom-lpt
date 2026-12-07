import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/bloom_models.dart';
import '../state/bloom_app_state.dart';
import '../theme/bloom_theme.dart';
import 'bloom_components.dart';

/// Opens a clean modal bottom sheet allowing learners to report typos,
/// ambiguous answer keys, or outdated DepEd/PRC policy items.
Future<void> showReportQuestionSheet({
  required BuildContext context,
  required BloomAppState appState,
  required LptQuestion question,
}) async {
  final cs = Theme.of(context).colorScheme;
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _ReportQuestionSheet(
      appState: appState,
      question: question,
    ),
  );

  if (submitted == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          appState.tr(
            'Thank you! Your report helps keep Bloom LPT accurate.',
            'Salamat! Malaking tulong ang ulat mo para mapanatiling tumpak ang mga tanong sa Bloom LPT.',
          ),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ReportQuestionSheet extends StatefulWidget {
  const _ReportQuestionSheet({
    required this.appState,
    required this.question,
  });

  final BloomAppState appState;
  final LptQuestion question;

  @override
  State<_ReportQuestionSheet> createState() => _ReportQuestionSheetState();
}

class _ReportQuestionSheetState extends State<_ReportQuestionSheet> {
  static const List<String> _reasons = [
    'Typo or grammar error',
    'Wrong or ambiguous answer key',
    'Outdated DepEd / PRC policy',
    'Unclear explanation',
  ];

  final TextEditingController _detailsController = TextEditingController();
  String _selectedReason = _reasons.first;
  bool _submitting = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await widget.appState.submitQuestionReport(
      questionId: widget.question.id,
      reason: _selectedReason,
      details: _detailsController.text,
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        BloomSpacing.xl,
        BloomSpacing.md,
        BloomSpacing.xl,
        BloomSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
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
            Row(
              children: [
                Icon(Icons.flag_outlined, size: 20, color: cs.secondary),
                const SizedBox(width: BloomSpacing.xs),
                Expanded(
                  child: Text(
                    widget.appState.tr(
                      'Report Question Issue',
                      'Mag-ulat ng Problema sa Tanong',
                    ),
                    style: BloomTypography.headlineMd(color: cs.secondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              widget.question.prompt,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: BloomTypography.bodyMd(color: cs.onSurfaceVariant)
                  .copyWith(fontSize: 13),
            ),
            const SizedBox(height: BloomSpacing.md),
            Wrap(
              spacing: BloomSpacing.sm,
              runSpacing: BloomSpacing.sm,
              children: _reasons.map((reason) {
                final selected = _selectedReason == reason;
                return InkWell(
                  borderRadius: BorderRadius.circular(BloomRadius.full),
                  onTap: () => setState(() => _selectedReason = reason),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? BloomColors.primary
                          : cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(BloomRadius.full),
                      border: Border.all(
                        color: selected
                            ? BloomColors.primary
                            : cs.outlineVariant,
                      ),
                    ),
                    child: Text(
                      reason,
                      style: BloomTypography.labelMd(
                        color: selected
                            ? BloomColors.onPrimary
                            : cs.onSurface,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: BloomSpacing.md),
            TextField(
              controller: _detailsController,
              maxLines: 3,
              minLines: 2,
              inputFormatters: [
                LengthLimitingTextInputFormatter(240),
              ],
              decoration: InputDecoration(
                hintText: widget.appState.tr(
                  'Optional details (e.g., correct DepEd Order or typo)...',
                  'Opsyonal na detalye (hal., tamang DepEd Order o typo)...',
                ),
                filled: true,
                fillColor: cs.surfaceContainerLowest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(BloomRadius.md),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: BloomSpacing.lg),
            BloomPrimaryButton(
              label: _submitting
                  ? widget.appState.tr('Submitting...', 'Ipinapadala...')
                  : widget.appState.tr('Submit Report', 'Ipadala ang Ulat'),
              icon: Icons.send_rounded,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
