import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../repos/admin_repository.dart';
import 'admin_announcements_screen.dart';
import 'admin_fees_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_activity_logs_screen.dart';
import 'admin_settings_screen.dart';
import '../shared/academic_calendar_screen.dart';
import 'admin_slot_approvals_screen.dart';

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key, required this.repo});
  final AdminRepository repo;

  @override
  Widget build(BuildContext context) {
    Widget tile(String title, String subtitle, IconData icon, Widget page) => SoftCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.accentSoft, child: Icon(icon, color: AppColors.accent)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );

    return ScreenPadding(
      child: ListView(
        children: [
          const PageHero(eyebrow: 'Admin workspace', title: 'More', subtitle: 'Fees, announcements, reports and settings.'),
          tile('Academic calendar', 'Important dates and announcements by date', Icons.calendar_month_outlined, AcademicCalendarScreen(loader: () => repo.calendar())),
          const SizedBox(height: 10),
          tile('Fees', 'Set fees, record payments, view balances', Icons.account_balance_wallet_outlined, AdminFeesScreen(repo: repo)),
          const SizedBox(height: 10),
          tile('Announcements', 'Publish announcements to everyone, a batch, or a student', Icons.campaign_outlined, AdminAnnouncementsScreen(repo: repo)),
          const SizedBox(height: 10),
          tile('Reports', 'Attendance, performance, assignments, batches, mentors', Icons.bar_chart_rounded, AdminReportsScreen(repo: repo)),
          const SizedBox(height: 10),
          tile('Activity logs', 'Audit trail of actions across the system', Icons.history_rounded, AdminActivityLogsScreen(repo: repo)),
          const SizedBox(height: 10),
          tile('Settings', 'Institute details and academic calendar', Icons.settings_outlined, AdminSettingsScreen(repo: repo)),
        ],
      ),
    );
  }
}
