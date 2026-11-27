import 'package:flutter/material.dart';

import '../models/onboarding_models.dart';
import '../onboarding_controller.dart';

/// Material 3 bottom sheet displaying release highlights in English or বাংলা.
class WhatsNewSheet extends StatelessWidget {
  const WhatsNewSheet({
    super.key,
    required this.release,
    this.bangla = false,
  });

  final WhatsNewRelease release;
  final bool bangla;

  /// Shows [WhatsNewSheet] only when [release.version] has not been seen yet,
  /// and marks it seen automatically.
  static Future<bool> showIfNeeded(
    BuildContext context, {
    required OnboardingController controller,
    required WhatsNewRelease release,
    bool bangla = false,
    bool skipOnFirstInstall = true,
  }) async {
    final shouldShow = await controller.shouldShowWhatsNew(
      release.version,
      skipOnFirstInstall: skipOnFirstInstall,
    );
    if (!shouldShow || !context.mounted) return false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => WhatsNewSheet(release: release, bangla: bangla),
    );
    await controller.markWhatsNewSeen(release.version);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bullets = release.bullets(bangla: bangla);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    release.headline(bangla: bangla),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Chip(
                  label: Text('v${release.version}'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...bullets.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(item, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(bangla ? 'দারুণ!' : 'Got it!'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
