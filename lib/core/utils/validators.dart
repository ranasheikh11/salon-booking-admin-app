class AppValidators {
  AppValidators._();

  static final RegExp _bdPhone = RegExp(r'^01[3-9]\d{8}$');
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? requiredText(String? v, String label, {int minLength = 1}) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return '$label দিন';
    if (text.length < minLength) {
      return '$label কমপক্ষে $minLength অক্ষরের হতে হবে';
    }
    return null;
  }

  static String? email(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'ইমেইল লিখুন';
    if (!_email.hasMatch(text)) return 'সঠিক ইমেইল ঠিকানা দিন';
    return null;
  }

  static String? bdPhone(String? v, {bool optional = false}) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return optional ? null : 'মোবাইল নম্বর দিন';
    if (!_bdPhone.hasMatch(text)) {
      return '১১ ডিজিটের সঠিক বাংলাদেশি নম্বর দিন (01XXXXXXXXX)';
    }
    return null;
  }

  static String? positiveNumber(String? v, String label, {int min = 0}) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return '$label দিন';
    final parsed = num.tryParse(text);
    if (parsed == null || parsed < min) {
      return '$label কমপক্ষে $min হতে হবে';
    }
    return null;
  }
}
