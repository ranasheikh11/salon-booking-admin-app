import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../barbers/bloc/barber_bloc.dart';
import '../../../seats/bloc/seat_bloc.dart';
import '../../bloc/serial_bloc.dart';
import '../../bloc/serial_event.dart';
import '../../data/serial_model.dart';

class AssignSeatSheet extends StatefulWidget {
  final SerialModel serial;
  const AssignSeatSheet({super.key, required this.serial});

  static Future<void> show(BuildContext context, SerialModel serial) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => AssignSeatSheet(serial: serial),
    );
  }

  @override
  State<AssignSeatSheet> createState() => _AssignSeatSheetState();
}

class _AssignSeatSheetState extends State<AssignSeatSheet> {
  String? _seatId;
  String? _barberId;

  @override
  Widget build(BuildContext context) {
    final seats = context.watch<SeatBloc>().state.seats;
    final barbers = context.watch<BarberBloc>().state.barbers;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'সিরিয়াল #${widget.serial.serialNumber} সিটে বসান',
              style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String?>(
              initialValue: _seatId,
              isExpanded: true,
              dropdownColor: AppColors.surface,
              decoration: _dec('সিট নির্বাচন (ঐচ্ছিক)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('যেকোনো সিট', overflow: TextOverflow.ellipsis)),
                ...seats.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.label} (${s.status})', overflow: TextOverflow.ellipsis))),
              ],
              onChanged: (v) => setState(() => _seatId = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _barberId,
              isExpanded: true,
              dropdownColor: AppColors.surface,
              decoration: _dec('স্টাইলিস্ট নির্বাচন (ঐচ্ছিক)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('যেকোনো স্টাইলিস্ট', overflow: TextOverflow.ellipsis)),
                ...barbers.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name, overflow: TextOverflow.ellipsis))),
              ],
              onChanged: (v) => setState(() => _barberId = v),
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'নিশ্চিত করুন',
              fullWidth: true,
              onPressed: () {
                context.read<SerialBloc>().add(SerialStatusUpdated(
                      serialId: widget.serial.id,
                      status: 'in_seat',
                      assignedSeat: _seatId,
                      assignedBarber: _barberId,
                    ));
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );
}
