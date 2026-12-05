import 'package:flutter/material.dart';

class AppFormatters {
  AppFormatters._();

  static String price(num amount) => '৳${amount.toStringAsFixed(0)}';

  static String duration(int minutes) => '$minutes মিনিট';

  static const Map<String, String> _daysBn = {
    'Saturday': 'শনিবার',
    'Sunday': 'রবিবার',
    'Monday': 'সোমবার',
    'Tuesday': 'মঙ্গলবার',
    'Wednesday': 'বুধবার',
    'Thursday': 'বৃহস্পতিবার',
    'Friday': 'শুক্রবার',
  };

  static String dayBn(String day) => _daysBn[day] ?? day;

  static const Map<String, String> _statusBn = {
    'open': 'খোলা আছে',
    'break': 'বিরতি চলছে',
    'closed': 'বন্ধ আছে',
    'available': 'ফ্রি আছে',
    'busy': 'ব্যস্ত',
    'occupied': 'ব্যস্ত সিট',
    'off_today': 'আজ ছুটিতে',
    'maintenance': 'মেরামত চলছে',
    'waiting': 'অপেক্ষায়',
    'in_seat': 'সিটে আছেন',
    'completed': 'সম্পন্ন',
    'cancelled': 'বাতিল',
    'online': 'অনলাইন',
    'walk_in': 'ওয়াক-ইন',
    'cash': 'ক্যাশ',
    'bkash': 'বিকাশ',
    'nagad': 'নগদ',
  };

  static String statusLabel(String status) => _statusBn[status] ?? status;

  static TimeOfDay parseTime(String text, [TimeOfDay fallback = const TimeOfDay(hour: 9, minute: 30)]) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false).firstMatch(text.trim());
    if (m == null) return fallback;
    var h = int.parse(m.group(1)!) % 12;
    if (m.group(3)!.toUpperCase() == 'PM') h += 12;
    return TimeOfDay(hour: h, minute: int.parse(m.group(2)!));
  }

  static String formatTime(TimeOfDay t) {
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    final h = (t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod).toString().padLeft(2, '0');
    return '$h:${t.minute.toString().padLeft(2, '0')} $p';
  }

  static const shortDaysBn = ['শনি', 'রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র'];

  static Set<int> parseOpenDayIndices(String summary) {
    final s = summary.trim();
    if (s.isEmpty) return {0, 1, 2, 3, 4, 5};
    if (s.startsWith('প্রতিদিন')) return {0, 1, 2, 3, 4, 5, 6};
    if (s.startsWith('সাপ্তাহিক বন্ধ')) return {};
    final range = RegExp(r'^(শনি|রবি|সোম|মঙ্গল|বুধ|বৃহঃ|শুক্র)\s*[–-]\s*(শনি|রবি|সোম|মঙ্গল|বুধ|বৃহঃ|শুক্র)').firstMatch(s);
    if (range != null) {
      final a = shortDaysBn.indexOf(range.group(1)!);
      final b = shortDaysBn.indexOf(range.group(2)!);
      if (a != -1 && b != -1 && b >= a) return {for (var i = a; i <= b; i++) i};
    }
    final found = <int>{};
    for (var i = 0; i < shortDaysBn.length; i++) {
      if (s.contains(shortDaysBn[i])) found.add(i);
    }
    return found.isEmpty ? {0, 1, 2, 3, 4, 5} : found;
  }
}
