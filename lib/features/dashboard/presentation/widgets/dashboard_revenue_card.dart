import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../serials/bloc/serial_bloc.dart';
import '../../../serials/bloc/serial_state.dart';

class DashboardRevenueCard extends StatelessWidget {
  const DashboardRevenueCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SerialBloc, SerialState>(
      builder: (context, state) {
        final s = state.summary;
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('আজকের পেমেন্ট হিসাব (ম্যানুয়াল)', style: TextStyle(color: AppColors.ink, fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _col('ক্যাশ', AppFormatters.price(s.cashRevenue)),
                  _col('বিকাশ', AppFormatters.price(s.bkashRevenue)),
                  _col('নগদ', AppFormatters.price(s.nagadRevenue)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _col(String label, String amount) => Column(
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          const SizedBox(height: 3),
          Text(amount, style: const TextStyle(color: AppColors.accent, fontSize: 13.5, fontWeight: FontWeight.w700)),
        ],
      );
}
