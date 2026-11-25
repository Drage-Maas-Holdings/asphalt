import 'package:material_ui/material_ui.dart';

import '../claim.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 4, cover and checklist. It is the frame and its button until the report details and
/// the checklist are built.
class CoverStep extends StatelessWidget {
  const CoverStep({
    super.key,
    required this.claim,
    required this.saved,
    required this.onBack,
    required this.onNext,
  });

  final Claim? claim;
  final bool saved;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return StepFrame(
      step: ClaimStep.cover,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        onPressed: onNext,
        child: Text(ClaimStep.cover.button),
      ),
      body: const SizedBox.shrink(),
    );
  }
}
