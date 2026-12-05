import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../bloc/salon_settings_bloc.dart';
import '../../bloc/salon_settings_state.dart';
import '../../data/salon_settings_model.dart';

/// Clean sub-screen wrapper for individual settings sections.
class SettingsSubPage extends StatelessWidget {
  final String title;
  final Widget Function(SalonSettingsModel salon) builder;

  const SettingsSubPage({super.key, required this.title, required this.builder});

  static Future<void> push(
    BuildContext context, {
    required String title,
    required Widget Function(SalonSettingsModel salon) builder,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SettingsSubPage(title: title, builder: builder)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: AppColors.border)),
      ),
      body: BlocBuilder<SalonSettingsBloc, SalonSettingsState>(
        builder: (context, state) {
          final salon = state.salon;
          if (salon == null) return const SizedBox.shrink();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: builder(salon),
          );
        },
      ),
    );
  }
}
