import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/network_avatar.dart';
import '../../bloc/service_bloc.dart';
import '../../bloc/service_event.dart';
import '../../bloc/service_state.dart';
import 'service_form_sheet.dart';

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text('সার্ভিস ও রেট লিস্ট', style: TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              AppButton(label: '+ সার্ভিস যোগ', compact: true, onPressed: () => ServiceFormSheet.show(context)),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<ServiceBloc, ServiceState>(
            builder: (context, state) {
              if (state.viewStatus == ServiceViewStatus.loading && state.services.isEmpty) {
                return const AppLoader(fullScreen: true, label: 'সার্ভিস লোড হচ্ছে...');
              }
              if (state.services.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppEmptyState(
                    icon: Icons.content_cut,
                    title: 'কোনো সার্ভিস যোগ করা হয়নি',
                    description: 'সার্ভিসের নাম, রেট ও সময় যোগ করুন।',
                    actionLabel: '+ সার্ভিস যোগ করুন',
                    onAction: () => ServiceFormSheet.show(context),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
                itemCount: state.services.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final s = state.services[idx];
                  return AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        NetworkAvatar(imageUrl: s.imageUrl, fallbackIcon: Icons.content_cut, size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 13, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text('${AppFormatters.price(s.price)} • ${AppFormatters.duration(s.durationMinutes)} • ${s.category}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        AppSwitch(
                          value: s.isActive,
                          loading: state.togglingId == s.id,
                          onChanged: (_) => context.read<ServiceBloc>().add(ServiceToggled(s.id)),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                          onPressed: () => ServiceFormSheet.show(context, service: s),
                          icon: const Icon(Icons.edit_outlined, color: AppColors.accent, size: 17),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(width: 30, height: 32),
                          onPressed: () async {
                            final ok = await AppConfirmDialog.show(context, title: '${s.name} ডিলিট?', message: 'সার্ভিসটি মুছে ফেলতে চান?');
                            if (ok && context.mounted) context.read<ServiceBloc>().add(ServiceDeleted(s.id));
                          },
                          icon: const Icon(Icons.delete_outline, color: AppColors.dangerText, size: 17),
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
