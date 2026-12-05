import 'package:flutter/material.dart';
import 'package:salon_admin/core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.accent,
          child: Icon(Icons.content_cut, color: AppColors.accentInk, size: 28),
        ),
        SizedBox(height: 16),
        Text(
          'সেলুন অ্যাডমিন লগইন',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        SizedBox(height: 6),
        Text(
          'সিট, সিরিয়াল, স্টাইলিস্ট ও হিসাব পরিচালনা করতে লগইন করুন',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ],
    );
  }
}
