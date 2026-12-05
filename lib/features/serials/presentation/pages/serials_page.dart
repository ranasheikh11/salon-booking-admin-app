import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_confirm_dialog.dart';
import 'package:salon_admin/core/widgets/app_empty_state.dart';
import 'package:salon_admin/core/widgets/app_loader.dart';
import '../../bloc/serial_bloc.dart';
import '../../bloc/serial_event.dart';
import '../../bloc/serial_state.dart';
import '../widgets/add_walkin_sheet.dart';
import '../widgets/assign_seat_sheet.dart';
import '../widgets/complete_serial_sheet.dart';
import '../widgets/serial_card.dart';
import '../widgets/serial_filter_bar.dart';

class SerialsPage extends StatelessWidget {
  const SerialsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text('আজকের সিরিয়াল তালিকা', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              AppButton(label: '+ ওয়াক-ইন', compact: true, onPressed: () => AddWalkInSheet.show(context)),
            ],
          ),
        ),
        BlocBuilder<SerialBloc, SerialState>(
          builder: (context, state) => SerialFilterBar(
            activeFilter: state.activeFilter,
            onSelect: (f) => context.read<SerialBloc>().add(SerialsFetched(statusFilter: f)),
          ),
        ),
        Expanded(
          child: BlocBuilder<SerialBloc, SerialState>(
            builder: (context, state) {
              if (state.viewStatus == SerialViewStatus.loading && state.serials.isEmpty) {
                return const AppLoader(fullScreen: true, label: 'সিরিয়াল লোড হচ্ছে...');
              }
              if (state.serials.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppEmptyState(
                    icon: Icons.format_list_numbered,
                    title: 'কোনো সিরিয়াল পাওয়া যায়নি',
                    description: 'নতুন অনলাইন বুকিং এলে বা ওয়াক-ইন যোগ করলে এখানে দেখাবে।',
                    actionLabel: 'রিফ্রেশ করুন',
                    onAction: () => context.read<SerialBloc>().add(const SerialsFetched()),
                  ),
                );
              }
              return RefreshIndicator(
                color: AppColors.accent,
                onRefresh: () async => context.read<SerialBloc>().add(const SerialsFetched()),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: state.serials.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final s = state.serials[idx];
                    return SerialCard(
                      serial: s,
                      onCallInSeat: () => AssignSeatSheet.show(context, s),
                      onComplete: () => CompleteSerialSheet.show(context, s),
                      onCancel: () async {
                        final ok = await AppConfirmDialog.show(
                          context,
                          title: 'সিরিয়াল #${s.serialNumber} বাতিল?',
                          message: '${s.customerName}-এর সিরিয়ালটি বাতিল করতে চান?',
                        );
                        if (ok && context.mounted) {
                          context.read<SerialBloc>().add(SerialStatusUpdated(serialId: s.id, status: 'cancelled'));
                        }
                      },
                      onBlock: () async {
                        final ok = await AppConfirmDialog.show(
                          context,
                          title: 'কাস্টমার ব্লক করবেন?',
                          message: '${s.customerPhone} নম্বর ও ডিভাইস ব্লক করলে আর অনলাইন সিরিয়াল নিতে পারবে না।',
                          confirmLabel: 'ব্লক করুন',
                        );
                        if (ok && context.mounted) {
                          context.read<SerialBloc>().add(SerialCustomerBlocked(s.id));
                        }
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
