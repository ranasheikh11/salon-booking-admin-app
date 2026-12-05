import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../barbers/presentation/widgets/barbers_tab.dart';
import '../../../seats/presentation/widgets/seats_tab.dart';
import '../../../services/presentation/widgets/services_tab.dart';

class ShopManagePage extends StatelessWidget {
  const ShopManagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      animationDuration: const Duration(milliseconds: 380),
      child: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: const TabBar(
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              indicatorWeight: 2.5,
              indicatorColor: AppColors.accent,
              labelColor: AppColors.accent,
              unselectedLabelColor: AppColors.muted,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
              tabs: [
                Tab(height: 38, text: 'সিট'),
                Tab(height: 38, text: 'স্টাইলিস্ট'),
                Tab(height: 38, text: 'সার্ভিস'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                SeatsTab(),
                BarbersTab(),
                ServicesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
