import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../../theme/app_spacing.dart';

// Halaman riwayat catatan.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SecondaryPage(
      title: 'Riwayat catatan',
      children: [
        _InformationCard(
          icon: Icons.history_rounded,
          title: 'Riwayat catatan kesehatan',
          description:
              'Riwayat air minum, tidur, dan aktivitas akan '
              'ditampilkan setelah penyimpanan data diintegrasikan.',
        ),
      ],
    );
  }
}

// Halaman pengaturan target.
class DailyTargetScreen extends StatelessWidget {
  const DailyTargetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SecondaryPage(
      title: 'Target harian',
      children: [
        _InformationCard(
          icon: Icons.flag_outlined,
          title: 'Target kesehatan',
          description:
              'Pengaturan target akan tersedia setelah '
              'state management diimplementasikan.',
        ),
        SizedBox(height: AppSpacing.md),
        Card.filled(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.water_drop_outlined),
                title: Text('Air minum'),
                subtitle: Text('Target jumlah gelas per hari'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.bedtime_outlined),
                title: Text('Tidur'),
                subtitle: Text('Target durasi tidur'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.directions_walk),
                title: Text('Aktivitas fisik'),
                subtitle: Text('Target durasi aktivitas'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Halaman preferensi tampilan.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SecondaryPage(
      title: 'Preferensi tampilan',
      children: [
        Card.filled(
          child: ListTile(
            leading: Icon(Icons.brightness_auto_outlined),
            title: Text('Tema aplikasi'),
            subtitle: Text('Mengikuti pengaturan perangkat'),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          'Pengaturan tema secara manual akan dikembangkan '
          'pada tahap berikutnya.',
        ),
      ],
    );
  }
}

// Halaman informasi aplikasi.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _SecondaryPage(
      title: 'Tentang Vitalo',
      children: [
        Card.filled(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Icon(
                  Icons.spa_outlined,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Vitalo',
                  style: theme.textTheme.headlineMedium,
                ),
                const Text('Sehat, sedikit demi sedikit.'),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Vitalo merupakan aplikasi pencatatan kebiasaan '
                  'sehat yang mendukung SDG 3 '
                  '(Good Health and Well-Being).',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Card.filled(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.groups_outlined),
                title: Text('Tim pengembang'),
                subtitle: Text('Djarum Super'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.school_outlined),
                title: Text('Institusi'),
                subtitle: Text('Universitas Mikroskil'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.code),
                title: Text('Teknologi'),
                subtitle: Text('Flutter dan Dart'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Reusable layout untuk halaman sekunder.
class _SecondaryPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SecondaryPage({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: MaxWidthBox(
            maxWidth: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

// Reusable card untuk informasi sementara.
class _InformationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _InformationCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Icon(
              icon,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}