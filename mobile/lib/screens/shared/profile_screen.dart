import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/feedback.dart';
import '../../core/format.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/profile_view_model.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../screens/shell.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final AuthUser user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ProfileViewModel(
      studentRepo: widget.user.role == 'STUDENT'
          ? context.read<RepositoriesBundle>().student
          : null,
    );
    _vm.loadReport();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenPadding(
      child: ListView(
        children: [
          PageHero(
            eyebrow: 'Your account',
            title: 'Profile',
            subtitle: widget.user.role == 'STUDENT'
                ? 'Your full report, details, and account settings.'
                : 'Personal details, security and session settings.',
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.accent, AppColors.accent2],
              ),
              borderRadius: BorderRadius.circular(AppRadius.hero),
              boxShadow: AppShadows.lifted,
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -28,
                  top: -44,
                  child: Container(
                    width: 118,
                    height: 118,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Avatar(
                        widget.user.fullName,
                        imageUrl: widget.user.profileImage,
                        radius: 35,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.user.fullName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.title.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              _roleLabel(widget.user.role).toUpperCase(),
                              style: const TextStyle(
                                fontFamily: AppFonts.display,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (widget.user.role == 'STUDENT') ...[
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader('Your report'),
            _buildStudentReport(context),
          ],
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader('Account details'),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(
              children: [
                InfoRow('Role', _roleLabel(widget.user.role)),
                const Divider(height: 1),
                InfoRow('Email', widget.user.email),
                const Divider(height: 1),
                InfoRow('Phone', widget.user.phone),
                const Divider(height: 1),
                InfoRow('Status', widget.user.status),
                if (widget.user.studentId != null) ...[
                  const Divider(height: 1),
                  InfoRow('Student ID', widget.user.studentId),
                ],
                if (widget.user.mentorId != null) ...[
                  const Divider(height: 1),
                  InfoRow('Mentor ID', widget.user.mentorId),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader('Settings'),
          SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  ListTile(
                    leading: const IconBadge(
                      icon: Icons.lock_outline_rounded,
                      color: AppColors.accent,
                      tint: AppColors.accentSoft,
                      size: 38,
                    ),
                    title: const Text('Change password'),
                    subtitle: const Text('Requires your current password'),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.muted,
                    ),
                    onTap: () => _showChangePassword(),
                  ),
                  if (!kReleaseMode) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const IconBadge(
                        icon: Icons.dns_outlined,
                        color: AppColors.chartBlue,
                        tint: AppColors.infoSoft,
                        size: 38,
                      ),
                      title: const Text('Server URL'),
                      subtitle: Text(context.read<AuthViewModel>().serverUrl),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.muted,
                      ),
                      onTap: () => _showServerDialog(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ListenableBuilder(
            listenable: _vm,
            builder: (context, _) => OutlinedButton.icon(
              onPressed: _vm.signingOut ? null : _confirmSignOut,
              icon: const Icon(Icons.logout_rounded),
              label: Text(_vm.signingOut ? 'Signing out…' : 'Sign out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.negative,
                side: const BorderSide(color: AppColors.negativeSoft),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              Fmt.date(DateTime.now()),
              style: AppTextStyles.caption.copyWith(fontSize: 10.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentReport(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        if (_vm.loading) {
          return const SoftCard(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: InlineLoader(message: 'Loading your report…'),
            ),
          );
        }
        if (_vm.hasError) {
          return SoftCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ErrorView(_vm.error, onRetry: _vm.loadReport),
            ),
          );
        }
        final d = _vm.report;
        if (d == null) {
          return const SoftCard(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No report data available.'),
            ),
          );
        }
        final stats = d.stats;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SoftCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (d.batchName != null || d.courseTitle != null) ...[
                    if (d.courseTitle != null)
                      Text(d.courseTitle!, style: AppTextStyles.bodyStrong),
                    if (d.batchName != null)
                      Text(
                        'Batch: ${d.batchName}',
                        style: AppTextStyles.caption,
                      ),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _reportStatChip(
                        label: 'Attendance',
                        value: '${stats.attendancePercent}%',
                      ),
                      _reportStatChip(
                        label: 'Course progress',
                        value: '${stats.courseProgress}%',
                      ),
                      _reportStatChip(
                        label: 'Submitted',
                        value: '${stats.assignmentsSubmitted}',
                      ),
                      _reportStatChip(
                        label: 'Avg marks',
                        value: '${stats.averageMarks}',
                      ),
                      _reportStatChip(
                        label: 'Upcoming tasks',
                        value: '${stats.upcomingAssignments}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (d.courseProgress.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const SectionHeader('Course progress'),
              SoftCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (final cp in d.courseProgress) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(cp.title, style: AppTextStyles.body),
                          ),
                          Text(
                            '${cp.percent}%',
                            style: AppTextStyles.bodyStrong,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: (cp.percent.clamp(0, 100)) / 100,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ],
            if (d.marks.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const SectionHeader('Latest marks'),
              SoftCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      for (final m in d.marks.take(5)) ...[
                        ListTile(
                          dense: true,
                          title: Text(
                            m.assignmentTitle ?? 'Assignment',
                            style: AppTextStyles.body,
                          ),
                          subtitle: Text(
                            m.status,
                            style: AppTextStyles.caption,
                          ),
                          trailing: Text(
                            m.marks != null && m.maxMarks != null
                                ? '${m.marks}/${m.maxMarks}'
                                : (m.marks?.toString() ?? '-'),
                            style: AppTextStyles.bodyStrong,
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            if (d.assignments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              const SectionHeader('Upcoming assignments'),
              SoftCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      for (final a in d.assignments.take(5)) ...[
                        ListTile(
                          dense: true,
                          title: Text(a.title, style: AppTextStyles.body),
                          subtitle: Text(
                            a.courseTitle ?? '',
                            style: AppTextStyles.caption,
                          ),
                          trailing: Text(
                            a.dueDate != null ? Fmt.date(a.dueDate) : '-',
                            style: AppTextStyles.caption,
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String _roleLabel(String role) => role == 'ADMIN'
      ? 'Administrator'
      : role == 'MENTOR'
      ? 'Mentor'
      : 'Student';

  bool _strongPassword(String value) =>
      value.length >= 8 &&
      value.contains(RegExp(r'[A-Z]')) &&
      value.contains(RegExp(r'[a-z]')) &&
      value.contains(RegExp(r'[0-9]'));

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    AppFeedback.error(context, message);
  }

  Future<void> _confirmSignOut() async {
    if (_vm.signingOut || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _vm.setSigningOut(true);
    try {
      await context.read<AuthViewModel>().signOut();
    } on Object catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          error,
          message: 'Could not sign out. Please try again.',
        );
      }
    } finally {
      if (mounted) _vm.setSigningOut(false);
    }
  }

  Future<void> _showChangePassword() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final auth = context.read<AuthViewModel>();
    var busy = false;
    bool? changed;
    try {
      changed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Change password'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: current,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current password',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: next,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password'),
                ),
                const SizedBox(height: 8),
                const Text(
                  'At least 8 characters with upper, lower and numeric characters.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: busy
                    ? null
                    : () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        final currentPassword = current.text;
                        final newPassword = next.text;
                        if (currentPassword.trim().isEmpty) {
                          _showError(
                            dialogContext,
                            'Enter your current password.',
                          );
                          return;
                        }
                        if (!_strongPassword(newPassword)) {
                          _showError(
                            dialogContext,
                            'Use at least 8 characters with upper, lower and numeric characters.',
                          );
                          return;
                        }
                        setDialogState(() => busy = true);
                        final ok = await auth.changePassword(
                          currentPassword,
                          newPassword,
                        );
                        if (!dialogContext.mounted) return;
                        setDialogState(() => busy = false);
                        if (ok) {
                          Navigator.pop(dialogContext, true);
                        } else {
                          _showError(
                            dialogContext,
                            auth.error ?? 'Could not change the password.',
                          );
                        }
                      },
                child: Text(busy ? 'Updating…' : 'Update'),
              ),
            ],
          ),
        ),
      );
    } finally {
      current.dispose();
      next.dispose();
    }
    if (changed != true || !mounted) return;
    AppFeedback.success(
      context,
      'Password changed. Sign in again to continue.',
    );
    await auth.signOut();
  }

  Widget _reportStatChip({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.bodyStrong),
        ],
      ),
    );
  }

  Future<void> _showServerDialog() async {
    final auth = context.read<AuthViewModel>();
    final controller = TextEditingController(text: auth.serverUrl);
    var busy = false;
    String? errorText;
    bool? saved;
    try {
      saved = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Server URL'),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: 'API base URL',
                errorText: errorText,
              ),
              onChanged: (_) {
                if (errorText != null) setDialogState(() => errorText = null);
              },
            ),
            actions: [
              TextButton(
                onPressed: busy
                    ? null
                    : () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        final url = controller.text.trim();
                        if (url.isEmpty ||
                            (!url.startsWith('http://') &&
                                !url.startsWith('https://'))) {
                          setDialogState(() {
                            errorText =
                                'Enter a URL starting with http:// or https://';
                          });
                          return;
                        }
                        final confirmed = await showDialog<bool>(
                          context: dialogContext,
                          builder: (confirmContext) => AlertDialog(
                            title: const Text('Change server?'),
                            content: const Text(
                              'Changing the server signs you out so tokens and data from the old server are not reused.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(confirmContext, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(confirmContext, true),
                                child: const Text('Change server'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed != true || !dialogContext.mounted) return;
                        setDialogState(() => busy = true);
                        final ok = await auth.updateServerUrl(url);
                        if (!dialogContext.mounted) return;
                        setDialogState(() => busy = false);
                        if (ok) {
                          Navigator.pop(dialogContext, true);
                        } else {
                          _showError(
                            dialogContext,
                            auth.error ?? 'Could not save server URL.',
                          );
                        }
                      },
                child: Text(busy ? 'Saving…' : 'Save'),
              ),
            ],
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
    if (saved != true || !mounted) return;
    AppFeedback.success(context, 'Server updated. Sign in again to continue.');
    await auth.signOut();
  }
}
