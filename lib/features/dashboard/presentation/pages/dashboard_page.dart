import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_confirm_dialog.dart';
import 'package:salon_admin/features/salon_settings/bloc/salon_settings_bloc.dart';
import 'package:salon_admin/features/salon_settings/bloc/salon_settings_event.dart';
import 'package:salon_admin/features/salon_settings/bloc/salon_settings_state.dart';
import 'package:salon_admin/features/serials/bloc/serial_bloc.dart';
import 'package:salon_admin/features/serials/bloc/serial_event.dart';
import 'package:salon_admin/features/serials/presentation/widgets/add_walkin_sheet.dart';
import '../widgets/dashboard_revenue_card.dart';
import '../widgets/dashboard_stats_grid.dart';
import '../widgets/dashboard_status_card.dart';

class DashboardPage extends StatelessWidget {
  final Future<void> Function() onRefreshAll;
  final VoidCallback? onOpenSettings;

  const DashboardPage({super.key, required this.onRefreshAll, this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.card,
      onRefresh: onRefreshAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BlocBuilder<SalonSettingsBloc, SalonSettingsState>(
            builder: (context, state) => DashboardStatusCard(
              salon: state.salon,
              loading: state.actionLoading,
              onChangeStatus: (s, note) =>
                  context.read<SalonSettingsBloc>().add(SalonStatusChanged(status: s, breakNote: note)),
            ),
          ),
          const SizedBox(height: 14),
          const DashboardStatsGrid(),
          const SizedBox(height: 14),
          const DashboardRevenueCard(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'ওয়াক-ইন সিরিয়াল',
                  compact: true,
                  icon: Icons.person_add_alt_1,
                  onPressed: () => AddWalkInSheet.show(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  label: 'নতুন দিন রিসেট',
                  variant: AppButtonVariant.outline,
                  compact: true,
                  icon: Icons.restart_alt,
                  onPressed: () => _confirmReset(context),
                ),
              ),
            ],
          ),
          if (onOpenSettings != null) ...[
            const SizedBox(height: 8),
            AppButton(
              label: 'কভার ছবি, স্টাইল ও গ্যালারি আপডেট',
              variant: AppButtonVariant.secondary,
              compact: true,
              fullWidth: true,
              icon: Icons.photo_library_outlined,
              onPressed: onOpenSettings,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await AppConfirmDialog.show(
      context,
      title: 'নতুন দিন রিসেট করবেন?',
      message: 'এটি করলে আজকের পরের নতুন সিরিয়াল আবার #১ থেকে শুরু হবে।',
      confirmLabel: 'রিসেট করুন',
    );
    if (ok && context.mounted) {
      context.read<SerialBloc>().add(const DailySerialsReset());
    }
  }
}
