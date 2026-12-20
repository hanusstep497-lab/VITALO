import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../../data/dummy_data.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/app_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';

    return parts
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  void _showPlaceholder(
    BuildContext context,
    String label,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '$label akan dikembangkan pada tahap berikutnya.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: MaxWidthBox(
          maxWidth: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kartu identitas pengguna.
              Card.filled(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      AppAvatar(
                        initials: _initials(DummyData.userName),
                        radius: 32,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              DummyData.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(
                              height: AppSpacing.xs,
                            ),
                            Text(
                              'Profil kesehatan',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Menu khusus pengelolaan akun.
              Card.filled(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.lock_outline_rounded,
                      ),
                      title: const Text('Akun dan privasi'),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                      ),
                      onTap: () => _showPlaceholder(
                        context,
                        'Akun dan privasi',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Kelola profil'),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                      ),
                      onTap: () => _showPlaceholder(
                        context,
                        'Kelola profil',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}