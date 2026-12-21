import 'package:material_ui/material_ui.dart';

import '../claim.dart';
import '../theme.dart';
import 'steps.dart';

/// The frame every step uses: the header with the back arrow and the Saved pill, the step's
/// place and progress bar, a scrolling body that opens with the step's heading, and the
/// step's action button fixed at the bottom with an optional footer under it.
class StepFrame extends StatelessWidget {
  const StepFrame({
    super.key,
    required this.title,
    required this.labels,
    required this.filled,
    required this.claim,
    required this.saved,
    required this.onBack,
    required this.action,
    required this.body,
    this.footer,
  });

  /// A frame for one of the five journey steps: "Step n of 5" and the step's subtitle above
  /// a bar filled up to the step.
  StepFrame.step({
    Key? key,
    required ClaimStep step,
    required Claim? claim,
    required bool saved,
    required VoidCallback onBack,
    required Widget action,
    required Widget body,
    Widget? footer,
  }) : this(
         key: key,
         title: step.title,
         labels: ['Step ${step.number} of 5', '\u00b7 ${step.subtitle}'],
         filled: step.number,
         claim: claim,
         saved: saved,
         onBack: onBack,
         action: action,
         body: body,
         footer: footer,
       );

  /// The heading at the top of the scrolling body.
  final String title;

  /// The small line above the bar. The first label keeps its width and the rest shrink with
  /// an ellipsis.
  final List<String> labels;

  /// How many of the five bar segments are filled.
  final int filled;

  final Claim? claim;

  /// Whether the last save succeeded, which shows the "Saved" pill.
  final bool saved;

  final VoidCallback onBack;

  /// The step's one action button, in the bar below the body.
  final Widget action;

  final Widget body;

  /// A widget under the action button, such as a line of small print.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.labelSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 24, 0),
            child: Row(
              children: [
                // 48 px tap target, 18 px chevron. The target reaches into the
                // side padding so the title starts about 58 px from the edge.
                IconButton(
                  key: const Key('header-back'),
                  tooltip: 'Back',
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          claim == null ? 'New claim' : 'Claim',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (claim != null) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            claim!.reference,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (saved)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Saved',
                      style: small?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(labels.first, style: _stepLabel(theme)),
                  for (final label in labels.skip(1)) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: _stepLabel(theme),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                key: const Key('step-progress'),
                children: [
                  for (var number = 1; number <= 5; number++) ...[
                    if (number > 1) const SizedBox(width: 5),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: number <= filled
                              ? asphaltGreen
                              : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  body,
                ],
              ),
            ),
          ),
        ),
        // The bar has the page colour, and a short fade above it lets the scrolling
        // body dissolve into it instead of ending at a hard edge.
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: -28,
              height: 28,
              child: IgnorePointer(
                child: DecoratedBox(
                  key: const Key('action-bar-fade'),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        scheme.surface.withValues(alpha: 0),
                        scheme.surface,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ColoredBox(
              color: scheme.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    action,
                    if (footer != null) ...[const SizedBox(height: 8), footer!],
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

TextStyle? _stepLabel(ThemeData theme) => theme.textTheme.labelSmall?.copyWith(
  fontSize: 11,
  fontWeight: FontWeight.w500,
  color: theme.colorScheme.onSurfaceVariant,
);

/// The intro line under a step's heading, in the muted text colour.
TextStyle introStyle(BuildContext context) => TextStyle(
  fontSize: 14,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

/// A button label with a trailing chevron, for the action bar's filled button.
class ActionLabel extends StatelessWidget {
  const ActionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(text, textAlign: TextAlign.center)),
      const SizedBox(width: 6),
      const Icon(Icons.chevron_right, size: 18),
    ],
  );
}

/// A small text action at the right of a section title.
class TitleAction {
  const TitleAction(this.label, this.onTap, {this.key});

  final String label;
  final VoidCallback? onTap;
  final Key? key;
}

/// A section title, with optional small text actions at the right, stacked.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.actions = const []});

  final String title;
  final List<TitleAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (actions.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final action in actions)
                InkWell(
                  key: action.key,
                  onTap: action.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      action.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// A tinted block with an optional leading icon, title and body, in the primary tint.
class InfoBlock extends StatelessWidget {
  const InfoBlock({super.key, required this.body, this.title, this.icon});

  final String body;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: color,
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
