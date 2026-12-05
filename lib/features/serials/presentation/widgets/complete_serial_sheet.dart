import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../bloc/serial_bloc.dart';
import '../../bloc/serial_event.dart';
import '../../data/serial_model.dart';

class CompleteSerialSheet extends StatefulWidget {
  final SerialModel serial;
  const CompleteSerialSheet({super.key, required this.serial});

  static Future<void> show(BuildContext context, SerialModel serial) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => CompleteSerialSheet(serial: serial),
    );
  }

  @override
  State<CompleteSerialSheet> createState() => _CompleteSerialSheetState();
}

class _CompleteSerialSheetState extends State<CompleteSerialSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  String _method = 'cash';

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: widget.serial.totalAmount.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'সিরিয়াল #${widget.serial.serialNumber} সম্পন্ন ও পেমেন্ট',
                style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  _chip('cash', 'ক্যাশ'),
                  _chip('bkash', 'বিকাশ'),
                  _chip('nagad', 'নগদ'),
                ],
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _amountCtrl,
                label: 'প্রাপ্ত টাকা (৳)',
                keyboardType: TextInputType.number,
                validator: (v) => AppValidators.positiveNumber(v, 'টাকার পরিমাণ'),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: 'কাজ সম্পন্ন হিসেবে সেভ করুন',
                fullWidth: true,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  final paid = double.tryParse(_amountCtrl.text.trim()) ?? widget.serial.totalAmount;
                  context.read<SerialBloc>().add(SerialStatusUpdated(
                        serialId: widget.serial.id,
                        status: 'completed',
                        paymentMethod: _method,
                        paidAmount: paid,
                      ));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String val, String label) {
    final selected = _method == val;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.accent,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(color: selected ? AppColors.accentInk : AppColors.ink, fontWeight: FontWeight.w600),
      onSelected: (_) => setState(() => _method = val),
    );
  }
}
