import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/strings.dart';
import '../../core/store/app_store.dart';
import '../premium/paywall_page.dart';

/// First-run value onboarding (plan v2): a quick value screen, then business
/// type, currency and goal - ending on the paywall with a visible close.
/// Answers seed the business profile defaults; everything stays editable.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  static Future<bool> isDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_done') ?? false;
  }

  static Future<void> markDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
  }

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pager = PageController();
  int _step = 0;
  String? _businessType;
  String? _goal;
  late String _currency = ref.read(appProvider).business.defaultCurrency;

  static const _bizTypes = [
    ('bizFreelancer', Icons.person_outline_rounded),
    ('bizAgency', Icons.groups_outlined),
    ('bizShop', Icons.storefront_outlined),
    ('bizServices', Icons.handyman_outlined),
    ('bizOther', Icons.more_horiz_rounded),
  ];

  static const _goals = [
    ('goalGetPaidFaster', Icons.bolt_rounded),
    ('goalLookProfessional', Icons.workspace_premium_outlined),
    ('goalTrackPayments', Icons.fact_check_outlined),
  ];

  // Currencies shown first: the markets this app localizes for.
  static const _topCurrencies = [
    'USD',
    'EUR',
    'TRY',
    'SAR',
    'GBP',
    'BRL',
    'AED',
    'EGP',
  ];

  void _next() {
    if (_step < 2) {
      _pager.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    // Seed defaults from the answers.
    final ctrl = ref.read(appProvider.notifier);
    final b = ref.read(appProvider).business;
    ctrl.saveBusiness(b.copyWith(defaultCurrency: _currency));
    await OnboardingPage.markDone();
    if (!mounted) return;
    await context.push<bool>('/paywall', extra: PaywallTrigger.onboarding);
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _step == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _step == i
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pager,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _welcome(theme),
                  _choices(
                    theme,
                    context.tr('onboardingBusinessTitle'),
                    _bizTypes,
                    _businessType,
                    (v) => _businessType = v,
                  ),
                  _currencyAndGoal(theme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _canContinue ? _next : null,
                child: Text(context.tr('onboardingContinue')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _canContinue => switch (_step) {
    0 => true,
    1 => _businessType != null,
    _ => _goal != null,
  };

  Widget _welcome(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: 88,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            context.tr('onboardingWelcomeTitle'),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('onboardingWelcomeBody'),
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _choices(
    ThemeData theme,
    String title,
    List<(String, IconData)> options,
    String? value,
    void Function(String) onPick,
  ) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        ...options.map(
          (o) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => onPick(o.$1)),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    width: value == o.$1 ? 2 : 1,
                    color: value == o.$1
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(o.$2, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr(o.$1),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    if (value == o.$1)
                      Icon(
                        Icons.check_circle_rounded,
                        color: theme.colorScheme.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _currencyAndGoal(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          context.tr('onboardingCurrencyTitle'),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final code in _topCurrencies)
              ChoiceChip(
                label: Text(code),
                selected: _currency == code,
                onSelected: (_) => setState(() => _currency = code),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          context.tr('onboardingGoalTitle'),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ..._goals.map(
          (g) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _goal = g.$1),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    width: _goal == g.$1 ? 2 : 1,
                    color: _goal == g.$1
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(g.$2, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr(g.$1),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    if (_goal == g.$1)
                      Icon(
                        Icons.check_circle_rounded,
                        color: theme.colorScheme.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
