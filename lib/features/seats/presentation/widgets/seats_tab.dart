import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_admin/core/theme/app_colors.dart';
import 'package:salon_admin/core/widgets/app_button.dart';
import 'package:salon_admin/core/widgets/app_confirm_dialog.dart';
import 'package:salon_admin/core/widgets/app_empty_state.dart';
import 'package:salon_admin/core/widgets/app_loader.dart';
import '../../bloc/seat_bloc.dart';
import '../../bloc/seat_event.dart';
import '../../bloc/seat_state.dart';
import 'add_seat_sheet.dart';
import 'seat_card.dart';

class SeatsTab extends StatelessWidget {
  const SeatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text('সিট ম্যানেজমেন্ট', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              AppButton(label: '+ সিট যোগ', compact: true, onPressed: () => AddSeatSheet.show(context)),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<SeatBloc, SeatState>(
            builder: (context, state) {
              if (state.viewStatus == SeatViewStatus.loading && state.seats.isEmpty) {
                return const AppLoader(fullScreen: true, label: 'সিট লোড হচ্ছে...');
              }
              if (state.seats.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppEmptyState(
                    icon: Icons.event_seat_outlined,
                    title: 'কোনো সিট যোগ করা হয়নি',
                    description: 'সেলুনের সিট যোগ করলে লাইভ স্ট্যাটাস দেখা যাবে।',
                    actionLabel: '+ সিট যোগ করুন',
                    onAction: () => AddSeatSheet.show(context),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: state.seats.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final seat = state.seats[idx];
                  return SeatCard(
                    seat: seat,
                    onStatusChange: (status) =>
                        context.read<SeatBloc>().add(SeatStatusUpdated(id: seat.id, status: status)),
                    onDelete: () async {
                      final ok = await AppConfirmDialog.show(
                        context,
                        title: '${seat.label} ডিলিট?',
                        message: 'সিটটি স্থায়ীভাবে মুছে ফেলতে চান?',
                      );
                      if (ok && context.mounted) {
                        context.read<SeatBloc>().add(SeatDeleted(seat.id));
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
