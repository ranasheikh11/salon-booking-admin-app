import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../barbers/bloc/barber_bloc.dart';
import '../../../barbers/bloc/barber_state.dart';
import '../../../reviews/bloc/review_bloc.dart';
import '../../../salon_settings/bloc/salon_settings_bloc.dart';
import '../../../salon_settings/bloc/salon_settings_state.dart';
import '../../../seats/bloc/seat_bloc.dart';
import '../../../seats/bloc/seat_state.dart';
import '../../../serials/bloc/serial_bloc.dart';
import '../../../serials/bloc/serial_state.dart';
import '../../../services/bloc/service_bloc.dart';
import '../../../services/bloc/service_state.dart';

class BlocFeedbackListener extends StatelessWidget {
  final Widget child;
  const BlocFeedbackListener({super.key, required this.child});

  void _notify(BuildContext context, String msg, String err) {
    if (err.isNotEmpty) {
      AppSnackbar.show(context, message: err, type: AppSnackType.error);
    } else if (msg.isNotEmpty) {
      AppSnackbar.show(context, message: msg, type: AppSnackType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SerialBloc, SerialState>(listener: (c, s) => _notify(c, s.message, s.errorMessage)),
        BlocListener<BarberBloc, BarberState>(listener: (c, s) => _notify(c, s.message, s.errorMessage)),
        BlocListener<SeatBloc, SeatState>(listener: (c, s) => _notify(c, s.message, s.errorMessage)),
        BlocListener<ServiceBloc, ServiceState>(listener: (c, s) => _notify(c, s.message, s.errorMessage)),
        BlocListener<SalonSettingsBloc, SalonSettingsState>(listener: (c, s) => _notify(c, s.message, s.errorMessage)),
        BlocListener<ReviewBloc, ReviewState>(listener: (c, s) => _notify(c, s.message, s.errorMessage)),
      ],
      child: child,
    );
  }
}
