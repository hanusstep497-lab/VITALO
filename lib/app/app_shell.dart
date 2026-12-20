import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../features/habits/habit_tracker_screen.dart';
import '../features/home/home_screen.dart';
import '../features/insight/insight_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reminders/reminder_screen.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import 'routes.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Menu navigasi utama.
  static const _titles = [
    'Beranda',
    'Kebiasaan',
    'Insight',
    'Profil',
  ];

  static const _icons = [
    Icons.home_outlined,
    Icons.check_circle_outline,
    Icons.insights_outlined,
    Icons.person_outline,
  ];

  static const _selectedIcons = [
    Icons.home,
    Icons.check_circle,
    Icons.insights,
    Icons.person,
  ];

  static const _profileIndex = 3;

  static const List<Widget> _tabs = [
    HomeScreen(),
    HabitTrackerScreen(),
    InsightScreen(),
    ProfileScreen(),
  ];

  final ReminderDraft _reminderDraft = ReminderDraft();

  int _index = 0;

  // Perpindahan halaman utama.
  void _onSelectTab(int index) {
    if (index == _index) return;

    setState(() {
      _index = index;
    });
  }

  // Membuka halaman tambah catatan.
  Future<void> _openAddEntry() async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.addEntry,
    );

    if (!mounted || saved != true) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Catatan tersimpan'),
        ),
      );
  }

  // Menutup Drawer lalu membuka route sekunder.
  void _openDrawerRoute(
    String route, {
    Object? arguments,
  }) {
    final navigator = Navigator.of(context);

    navigator.pop();

    navigator.pushNamed(
      route,
      arguments: arguments,
    );
  }

  // Konfirmasi keluar dari aplikasi.
  Future<void> _confirmLogout() async {
    Navigator.of(context).pop();

    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: const Text('Keluar dari Vitalo?'),
        content: const Text(
          'Kamu bisa masuk lagi kapan saja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  // Drawer hanya berisi menu sekunder.
  Widget _buildDrawer() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.spa_outlined,
                    size: 36,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Vitalo',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Sehat, sedikit demi sedikit.',
                    style: TextStyle(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: const Text('Riwayat catatan'),
              onTap: () => _openDrawerRoute(
                AppRoutes.history,
              ),
            ),

            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Target harian'),
              onTap: () => _openDrawerRoute(
                AppRoutes.dailyTarget,
              ),
            ),

            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Pengingat'),
              onTap: () => _openDrawerRoute(
                AppRoutes.reminders,
                arguments: _reminderDraft,
              ),
            ),

            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Preferensi tampilan'),
              onTap: () => _openDrawerRoute(
                AppRoutes.appearance,
              ),
            ),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang Vitalo'),
              onTap: () => _openDrawerRoute(
                AppRoutes.about,
              ),
            ),

            const Divider(),

            ListTile(
              leading: Icon(
                Icons.logout_rounded,
                color: scheme.error,
              ),
              title: Text(
                'Keluar',
                style: TextStyle(color: scheme.error),
              ),
              onTap: _confirmLogout,
            ),
          ],
        ),
      ),
    );
  }

  // NavigationBar untuk layar kecil.
  Widget _buildNavigationBar(Duration duration) {
    return NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: _onSelectTab,
      animationDuration: duration,
      destinations: [
        for (int i = 0; i < _titles.length; i++)
          NavigationDestination(
            icon: Icon(_icons[i]),
            selectedIcon: Icon(_selectedIcons[i]),
            label: _titles[i],
          ),
      ],
    );
  }

  // NavigationRail menggantikan NavigationBar pada layar lebar.
  Widget _buildNavigationRail() {
    return NavigationRail(
      selectedIndex: _index,
      onDestinationSelected: _onSelectTab,
      labelType: NavigationRailLabelType.all,
      groupAlignment: -1,
      destinations: [
        for (int i = 0; i < _titles.length; i++)
          NavigationRailDestination(
            icon: Icon(_icons[i]),
            selectedIcon: Icon(_selectedIcons[i]),
            label: Text(_titles[i]),
          ),
      ],
    );
  }

  // Menjaga state halaman ketika berpindah tab.
  Widget _buildTabContent(Duration duration) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (int i = 0; i < _tabs.length; i++)
          _TabFade(
            active: i == _index,
            duration: duration,
            child: _tabs[i],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context);

    Duration dur(Duration d) {
      return reduceMotion ? Duration.zero : d;
    }

    final showFab = _index != _profileIndex;

    final useRail =
        context.screenSize == ScreenSize.expanded &&
        MediaQuery.sizeOf(context).height >= 420;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: AnimatedSwitcher(
          duration: dur(AppMotion.normal),
          switchInCurve: AppMotion.curve,
          switchOutCurve: AppMotion.curve,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [
              ...previous,
              if (current != null) current,
            ],
          ),
          child: Text(
            _titles[_index],
            key: ValueKey<int>(_index),
          ),
        ),
      ),

      drawer: _buildDrawer(),

      body: Row(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,
        children: [
          if (useRail)
            _buildNavigationRail()
          else
            const SizedBox.shrink(),

          if (useRail)
            const VerticalDivider(width: 1)
          else
            const SizedBox.shrink(),

          Expanded(
            child: MaxWidthBox(
              maxWidth: 960,
              child: _buildTabContent(
                dur(AppMotion.normal),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: useRail
          ? null
          : _buildNavigationBar(
              dur(AppMotion.fast),
            ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat,

      floatingActionButton: IgnorePointer(
        ignoring: !showFab,
        child: ExcludeSemantics(
          excluding: !showFab,
          child: ExcludeFocus(
            excluding: !showFab,
            child: AnimatedScale(
              scale: showFab ? 1 : 0,
              duration: dur(AppMotion.fast),
              curve: AppMotion.curve,
              child: FloatingActionButton.extended(
                heroTag: null,
                onPressed: _openAddEntry,
                icon: const Icon(Icons.add),
                label: const Text('Catat'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Animasi perpindahan tab dari versi UTS.
class _TabFade extends StatelessWidget {
  const _TabFade({
    required this.active,
    required this.duration,
    required this.child,
  });

  final bool active;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: active ? 1 : 0,
      duration: duration,
      curve: AppMotion.curve,
      child: IgnorePointer(
        ignoring: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: ExcludeFocus(
            excluding: !active,
            child: TickerMode(
              enabled: active,
              child: PrimaryScrollController.none(
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}