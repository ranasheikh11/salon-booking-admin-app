import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../barbers/bloc/barber_bloc.dart';
import '../../../seats/bloc/seat_bloc.dart';
import '../../../serials/bloc/serial_bloc.dart';
import '../../../serials/bloc/serial_state.dart';

class DashboardStatsGrid extends StatelessWidget {
  const DashboardStatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SerialBloc, SerialState>(
      builder: (context, serialState) {
        final seats = context.watch<SeatBloc>().state.seats;
        final barbers = context.watch<BarberBloc>().state.barbers;
        final freeSeats = seats.where((s) => s.status == 'available').length;
        final onDuty = barbers.where((b) => b.dutyStatus != 'off_today').length;
        final sum = serialState.summary;

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: [
            _tile('আজকের আয়', AppFormatters.price(sum.totalRevenue), '${sum.completedCount} জন সম্পন্ন', Icons.payments_outlined),
            _tile('অপেক্ষমাণ / সিটে', '${sum.waitingCount} / ${sum.inSeatCount}', 'মোট সিরিয়াল: ${sum.totalSerials}', Icons.format_list_numbered),
            _tile('খালি সিট', '$freeSeats / ${seats.length}', 'এখনই বসা যাবে', Icons.event_seat_outlined),
            _tile('ডিউটিতে স্টাইলিস্ট', '$onDuty / ${barbers.length}', 'অনলাইন: ${sum.onlineCount} • ওয়াক-ইন: ${sum.walkInCount}', Icons.people_outline),
          ],
        );
      },
    );
  }

  Widget _tile(String title, String val, String hint, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ),
              Icon(icon, color: AppColors.accent, size: 15),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(val, style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 10)),
        ],
      ),
    );
  }
}
