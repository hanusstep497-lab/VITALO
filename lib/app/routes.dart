import 'package:flutter/material.dart';

import '../features/add_entry/add_entry_screen.dart';
import '../features/login/login_screen.dart';
import '../features/reminders/reminder_screen.dart';
import '../features/settings/secondary_screens.dart';
import 'app_shell.dart';

class AppRoutes {
  // Route utama versi UTS.
  static const login = '/login';
  static const shell = '/app';
  static const addEntry = '/add';

  // Route sekunder M9.
  static const history = '/history';
  static const dailyTarget = '/daily-target';
  static const reminders = '/reminders';
  static const appearance = '/appearance';
  static const about = '/about';

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        shell: (_) => const AppShell(),
        addEntry: (_) => const AddEntryScreen(),

        history: (_) => const HistoryScreen(),
        dailyTarget: (_) => const DailyTargetScreen(),

        reminders: (context) {
          final arguments =
              ModalRoute.of(context)?.settings.arguments;

          return ReminderScreen(
            draft: arguments is ReminderDraft
                ? arguments
                : ReminderDraft(),
          );
        },

        appearance: (_) => const AppearanceScreen(),
        about: (_) => const AboutScreen(),
      };
}