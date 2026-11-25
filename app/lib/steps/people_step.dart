import 'package:material_ui/material_ui.dart';

import '../claim.dart';
import '../journey/step_frame.dart';
import '../journey/steps.dart';

/// Step 2, vehicles and people. It is the frame and its button until the cards and the form
/// are built.
class PeopleStep extends StatelessWidget {
  const PeopleStep({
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
      step: ClaimStep.people,
      claim: claim,
      saved: saved,
      onBack: onBack,
      action: FilledButton(
        onPressed: onNext,
        child: Text(ClaimStep.people.button),
      ),
      body: const SizedBox.shrink(),
    );
  }
}
