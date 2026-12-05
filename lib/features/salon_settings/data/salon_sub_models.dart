import '../../../core/utils/json_parser.dart';

class GalleryImageItem {
  final String url;
  final String publicId;
  final String caption;

  const GalleryImageItem({required this.url, required this.publicId, this.caption = ''});

  factory GalleryImageItem.fromJson(Map<String, dynamic> json) {
    return GalleryImageItem(
      url: JsonParser.asString(json['url']),
      publicId: JsonParser.asString(json['publicId']),
      caption: JsonParser.asString(json['caption']),
    );
  }
}

class ScheduleDayItem {
  final String day;
  final bool isOpen;
  final String openTime;
  final String closeTime;

  const ScheduleDayItem({
    required this.day,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  factory ScheduleDayItem.fromJson(Map<String, dynamic> json) {
    return ScheduleDayItem(
      day: JsonParser.asString(json['day']),
      isOpen: JsonParser.asBool(json['isOpen'], true),
      openTime: JsonParser.asString(json['openTime'], '09:30 AM'),
      closeTime: JsonParser.asString(json['closeTime'], '10:00 PM'),
    );
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        'isOpen': isOpen,
        'openTime': openTime,
        'closeTime': closeTime,
      };
}

class FooterSettingsModel {
  final String aboutText;
  final String openingSummary;
  final String email;
  final String whatsapp;
  final String facebookUrl;
  final String instagramUrl;
  final String copyrightText;
  final String developerNote;

  const FooterSettingsModel({
    this.aboutText = '',
    this.openingSummary = '',
    this.email = '',
    this.whatsapp = '',
    this.facebookUrl = '',
    this.instagramUrl = '',
    this.copyrightText = '',
    this.developerNote = '',
  });

  factory FooterSettingsModel.fromJson(Map<String, dynamic> json) {
    return FooterSettingsModel(
      aboutText: JsonParser.asString(json['aboutText']),
      openingSummary: JsonParser.asString(json['openingSummary']),
      email: JsonParser.asString(json['email']),
      whatsapp: JsonParser.asString(json['whatsapp']),
      facebookUrl: JsonParser.asString(json['facebookUrl']),
      instagramUrl: JsonParser.asString(json['instagramUrl']),
      copyrightText: JsonParser.asString(json['copyrightText']),
      developerNote: JsonParser.asString(json['developerNote']),
    );
  }
}
