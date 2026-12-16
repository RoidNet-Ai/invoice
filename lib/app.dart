import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/banner_ad_bar.dart';
import 'core/l10n/strings.dart';
import 'core/models/models.dart';
import 'core/store/app_store.dart';
import 'core/theme/app_theme.dart';
import 'features/clients/client_editor_page.dart';
import 'features/clients/clients_page.dart';
import 'features/documents/document_detail_page.dart';
import 'features/documents/document_editor_page.dart';
import 'features/documents/documents_page.dart';
import 'features/home/home_page.dart';
import 'features/items/item_editor_page.dart';
import 'features/items/items_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/pdf/pdf_preview_page.dart';
import 'features/premium/paywall_gate.dart';
import 'features/premium/paywall_page.dart';
import 'features/premium/premium_page.dart';
import 'features/settings/backup_page.dart';
import 'features/settings/business_profile_page.dart';
import 'features/settings/defaults_page.dart';
import 'features/settings/design_page.dart';
import 'features/settings/settings_page.dart';
import 'features/reports/reports_page.dart';
import 'features/settings/recurring_page.dart';
import 'features/splash/splash_page.dart';

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/home', builder: (_, _) => const HomePage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/documents',
              builder: (_, _) => const DocumentsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/clients', builder: (_, _) => const ClientsPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/items', builder: (_, _) => const ItemsPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/doc/new/:type',
      builder: (_, state) =>
          NewDocumentGate(docType: docTypeFrom(state.pathParameters['type'])),
    ),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
    GoRoute(
      path: '/paywall',
      builder: (_, state) => PaywallPage(
        trigger: state.extra is PaywallTrigger
            ? state.extra as PaywallTrigger
            : PaywallTrigger.settings,
      ),
    ),
    GoRoute(
      path: '/doc/:id',
      builder: (_, state) =>
          DocumentDetailPage(docId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/doc/:id/edit',
      builder: (_, state) =>
          DocumentEditorPage(docId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/doc/:id/preview',
      builder: (_, state) => PdfPreviewPage(docId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/client/new', builder: (_, _) => const ClientEditorPage()),
    GoRoute(
      path: '/client/:id',
      builder: (_, state) =>
          ClientEditorPage(clientId: state.pathParameters['id']),
    ),
    GoRoute(path: '/item/new', builder: (_, _) => const ItemEditorPage()),
    GoRoute(
      path: '/item/:id',
      builder: (_, state) => ItemEditorPage(itemId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/settings/business',
      builder: (_, _) => const BusinessProfilePage(),
    ),
    GoRoute(
      path: '/settings/defaults',
      builder: (_, _) => const DefaultsPage(),
    ),
    GoRoute(path: '/settings/design', builder: (_, _) => const DesignPage()),
    GoRoute(path: '/settings/backup', builder: (_, _) => const BackupPage()),
    GoRoute(
      path: '/settings/recurring',
      builder: (_, _) => const RecurringPage(),
    ),
    GoRoute(path: '/reports', builder: (_, _) => const ReportsPage()),
    GoRoute(path: '/premium', builder: (_, _) => const PremiumPage()),
  ],
);

class InvoiceApp extends ConsumerWidget {
  const InvoiceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final systemLocale = View.of(context).platformDispatcher.locale;
    final effectiveCode = app.localeCode == 'system'
        ? systemLocale.languageCode
        : app.localeCode;
    final locale = app.localeCode == 'system' ? null : Locale(app.localeCode);
    final arabic = effectiveCode == 'ar';
    final mode = switch (app.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final accent = Color(app.business.accentColor);

    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => context.tr('appName'),
      locale: locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
        Locale('tr'),
        Locale('es'),
        Locale('de'),
        Locale('fr'),
        Locale('pt'),
      ],
      localeResolutionCallback: (l, supported) {
        const codes = {'en', 'ar', 'tr', 'es', 'de', 'fr', 'pt'};
        if (l != null && codes.contains(l.languageCode)) {
          return Locale(l.languageCode);
        }
        return const Locale('en');
      },
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: mode,
      theme: appTheme(
        Brightness.light,
        accent,
        arabic: arabic,
        fontFamily: brandFontFor(effectiveCode),
      ),
      darkTheme: appTheme(
        Brightness.dark,
        accent,
        arabic: arabic,
        fontFamily: brandFontFor(effectiveCode),
      ),
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  DateTime? _lastBackPress;

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: shell.currentIndex != 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        // Double-tap back to exit on the home tab (RoidNet standard).
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(context.tr('pressBackAgain')),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: shell,
        // Banner fully above the slim bottom bar on every tab; it collapses
        // to nothing while loading, on no-fill, and for Pro users.
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BannerAdBar(),
            MediaQuery(
          // Keep tab labels on one line even with large system font scale.
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.0),
          ),
          child: NavigationBar(
            height: 64,
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: context.tr('tabHome'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.description_outlined),
                selectedIcon: const Icon(Icons.description_rounded),
                label: context.tr('tabDocuments'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outline_rounded),
                selectedIcon: const Icon(Icons.people_rounded),
                label: context.tr('tabClients'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2_rounded),
                label: context.tr('tabItems'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings_rounded),
                label: context.tr('tabSettings'),
              ),
            ],
            ),
            ),
          ],
        ),
      ),
    );
  }
}
