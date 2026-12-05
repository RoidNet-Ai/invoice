import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Asks for a store rating through the official in-app review API only
/// (Play In-App Review / Apple StoreKit). Rules: never on first launch, only
/// after a clear success moment, only from the 3rd success on, at most once,
/// never gated by sentiment, no incentive, no custom "rate us" wording.
class ReviewPrompt {
  ReviewPrompt._();

  static const _successKey = 'review_success_count';
  static const _askedKey = 'review_asked';
  static const _minSuccesses = 3;

  static Future<void> afterSuccess() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final n = (prefs.getInt(_successKey) ?? 0) + 1;
      await prefs.setInt(_successKey, n);
      if (n < _minSuccesses || (prefs.getBool(_askedKey) ?? false)) return;
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await prefs.setBool(_askedKey, true);
        await review.requestReview();
      }
    } catch (_) {
      // Best effort only.
    }
  }
}

/// Invisible widget: records one success moment when it first appears with
/// [eligible] true, then lets [ReviewPrompt] decide whether to ask.
class ReviewPromptTrigger extends StatefulWidget {
  const ReviewPromptTrigger({super.key, required this.eligible});
  final bool eligible;

  @override
  State<ReviewPromptTrigger> createState() => _ReviewPromptTriggerState();
}

class _ReviewPromptTriggerState extends State<ReviewPromptTrigger> {
  @override
  void initState() {
    super.initState();
    if (widget.eligible) {
      Future<void>.delayed(
        const Duration(seconds: 2),
        ReviewPrompt.afterSuccess,
      );
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
