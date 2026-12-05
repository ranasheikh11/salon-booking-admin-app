class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://salon-booking-backend-rho.vercel.app/api/v1',
  );

  static const String _envWebsiteUrl = String.fromEnvironment(
    'WEBSITE_URL',
    defaultValue: 'https://salon-booking-website-six.vercel.app',
  );

  static String get socketUrl =>
      baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');

  static String get websiteUrl {
    if (_envWebsiteUrl.isNotEmpty) return _envWebsiteUrl;
    final uri = Uri.tryParse(socketUrl);
    if (uri == null || uri.host.isEmpty) return 'http://192.168.1.101:5173';
    return uri.hasPort && uri.port == 5000 ? uri.replace(port: 5173).toString() : uri.toString();
  }

  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String changePassword = '/auth/change-password';
  static const String fcmToken = '/auth/fcm-token';

  static const String salonOverview = '/salon/overview';
  static const String salon = '/salon';
  static const String salonStatus = '/salon/status';
  static const String salonGallery = '/salon/gallery';
  static String removeGallery(String publicId) =>
      '/salon/gallery/${Uri.encodeComponent(publicId)}';

  static const String barbers = '/barbers';
  static String barberById(String id) => '/barbers/$id';
  static String barberDuty(String id) => '/barbers/$id/duty-status';

  static const String seats = '/seats';
  static String seatById(String id) => '/seats/$id';
  static String seatStatus(String id) => '/seats/$id/status';

  static const String services = '/services';
  static String serviceById(String id) => '/services/$id';
  static String serviceToggle(String id) => '/services/$id/toggle';

  static const String serials = '/serials';
  static const String walkInSerial = '/serials/walk-in';
  static String serialStatus(String id) => '/serials/$id/status';
  static const String serialSummary = '/serials/summary';
  static const String resetDay = '/serials/reset-day';

  static const String adminReviews = '/reviews/admin';
  static String toggleReview(String id) => '/reviews/$id/toggle';
  static String deleteReview(String id) => '/reviews/$id';

  static const String uploadImage = '/upload/image';

  static const String blocked = '/blocked';
  static String blockFromSerial(String serialId) => '/blocked/from-serial/$serialId';
  static String unblockById(String id) => '/blocked/$id';
}
