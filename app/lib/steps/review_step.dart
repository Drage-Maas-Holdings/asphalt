import 'package:material_ui/material_ui.dart';

import '../claim.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 5, review claim. It is the frame until the claim pack's summary, the declaration and
/// the move to Ready are built.
class ReviewStep extends StatelessWidget {
  const ReviewStep({
    super.key,
    required this.claim,
    required this.saved,
    required this.onBack,
  });

  final Claim? claim;
  final bool saved;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return StepFrame(
      step: ClaimStep.review,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        onPressed: null,
        child: Text(ClaimStep.review.button),
      ),
      body: const SizedBox.shrink(),
    );
  }
}
