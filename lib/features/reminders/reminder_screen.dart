import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/section_title.dart';

// Model pengingat dari implementasi UTS.
class _Reminder {
  final String title;
  final IconData icon;
  final TimeOfDay time;
  final bool enabled;

  const _Reminder({
    required this.title,
    required this.icon,
    required this.time,
    this.enabled = true,
  });

  _Reminder copyWith({
    TimeOfDay? time,
    bool? enabled,
  }) {
    return _Reminder(
      title: title,
      icon: icon,
      time: time ?? this.time,
      enabled: enabled ?? this.enabled,
    );
  }
}

// Menampung pengaturan selama sesi AppShell masih berjalan.
class ReminderDraft {
  final List<_Reminder> _items = [
    const _Reminder(
      title: 'Minum air',
      icon: Icons.water_drop_rounded,
      time: TimeOfDay(hour: 10, minute: 0),
    ),
    const _Reminder(
      title: 'Tidur',
      icon: Icons.bedtime_rounded,
      time: TimeOfDay(hour: 21, minute: 30),
    ),
    const _Reminder(
      title: 'Jalan sore',
      icon: Icons.directions_walk_rounded,
      time: TimeOfDay(hour: 17, minute: 30),
      enabled: false,
    ),
  ];
}

class ReminderScreen extends StatefulWidget {
  final ReminderDraft draft;

  const ReminderScreen({
    super.key,
    required this.draft,
  });

  @override
  State<ReminderScreen> createState() =>
      _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  List<_Reminder> get _reminders => widget.draft._items;

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  void _toggle(int index, bool value) {
    setState(() {
      _reminders[index] =
          _reminders[index].copyWith(enabled: value);
    });
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminders[index].time,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(
          alwaysUse24HourFormat: true,
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _reminders[index] =
          _reminders[index].copyWith(time: picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.normal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengingat'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: MaxWidthBox(
            maxWidth: 600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionTitle('Pengingat harian'),
                const SizedBox(height: AppSpacing.sm),

                Card.filled(
                  child: Column(
                    children: [
                      for (int i = 0;
                          i < _reminders.length;
                          i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: AnimatedOpacity(
                                  opacity:
                                      _reminders[i].enabled
                                          ? 1
                                          : 0.45,
                                  duration: duration,
                                  curve: AppMotion.curve,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _reminders[i].icon,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.sm,
                                      ),
                                      Expanded(
                                        child: Text(
                                          _reminders[i].title,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed:
                                            _reminders[i].enabled
                                                ? () => _pickTime(i)
                                                : null,
                                        child: Text(
                                          _formatTime(
                                            _reminders[i].time,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Switch.adaptive(
                                value: _reminders[i].enabled,
                                onChanged: (value) =>
                                    _toggle(i, value),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                Text(
                  'Pengaturan tersimpan selama sesi aplikasi. '
                  'Penyimpanan permanen dan notifikasi '
                  'belum tersedia.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}