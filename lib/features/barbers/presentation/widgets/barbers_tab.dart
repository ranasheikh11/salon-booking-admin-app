import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/network_avatar.dart';
import '../../../../core/widgets/segmented_status_bar.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../bloc/barber_bloc.dart';
import '../../bloc/barber_event.dart';
import '../../bloc/barber_state.dart';
import 'barber_form_sheet.dart';

class BarbersTab extends StatelessWidget {
  const BarbersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text('স্টাইলিস্ট ও টিম', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              AppButton(label: '+ স্টাইলিস্ট যোগ', compact: true, onPressed: () => BarberFormSheet.show(context)),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<BarberBloc, BarberState>(
            builder: (context, state) {
              if (state.status == BarberStatus.loading && state.barbers.isEmpty) {
                return const AppLoader(fullScreen: true, label: 'তথ্য লোড হচ্ছে...');
              }
              if (state.barbers.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppEmptyState(
                    icon: Icons.people_outline,
                    title: 'কোনো স্টাইলিস্ট যোগ করা হয়নি',
                    description: 'স্টাইলিস্টের ছবি ও বিস্তারিত তথ্য যোগ করুন।',
                    actionLabel: '+ স্টাইলিস্ট যোগ করুন',
                    onAction: () => BarberFormSheet.show(context),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: state.barbers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final b = state.barbers[idx];
                  return AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            NetworkAvatar(imageUrl: b.photoUrl, size: 42),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(b.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 13.5, fontWeight: FontWeight.w700)),
                                  Text('${b.specialty} • ${b.experienceYears} বছর', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                                ],
                              ),
                            ),
                            StatusPill(status: b.dutyStatus),
                            const SizedBox(width: 2),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                              onPressed: () => BarberFormSheet.show(context, barber: b),
                              icon: const Icon(Icons.edit_outlined, color: AppColors.accent, size: 17),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                              onPressed: () async {
                                final ok = await AppConfirmDialog.show(context, title: '${b.name} ডিলিট?', message: 'তালিকা থেকে মুছে ফেলতে চান?');
                                if (ok && context.mounted) context.read<BarberBloc>().add(BarberDeleted(b.id));
                              },
                              icon: const Icon(Icons.delete_outline, color: AppColors.dangerText, size: 17),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SegmentedStatusBar(
                          selected: b.dutyStatus,
                          options: const [
                            StatusSegmentOption('available', 'ফ্রি'),
                            StatusSegmentOption('busy', 'ব্যস্ত'),
                            StatusSegmentOption('off_today', 'ছুটি'),
                          ],
                          onSelected: (st) => context.read<BarberBloc>().add(BarberDutyUpdated(id: b.id, dutyStatus: st)),
                        ),
                      ],
                    ),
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
