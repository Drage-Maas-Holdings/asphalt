import 'package:material_ui/material_ui.dart';

import '../claim.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 3, evidence. It is the frame and its button until the photographs and the footage
/// list are built.
class EvidenceStep extends StatelessWidget {
  const EvidenceStep({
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
      step: ClaimStep.evidence,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        onPressed: onNext,
        child: Text(ClaimStep.evidence.button),
      ),
      body: const SizedBox.shrink(),
    );
  }
}
