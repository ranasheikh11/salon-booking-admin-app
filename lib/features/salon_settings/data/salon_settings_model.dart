import '../../../core/utils/json_parser.dart';
import 'salon_showcase_models.dart';
import 'salon_sub_models.dart';

class SalonSettingsModel {
  final String name;
  final String tagline;
  final String phone;
  final String address;
  final String mapUrl;
  final String status;
  final String breakNote;
  final String coverUrl;
  final String coverPublicId;
  final List<String> facilities;
  final List<GalleryImageItem> gallery;
  final List<ScheduleDayItem> schedule;
  final FooterSettingsModel footer;
  final WhyChooseUsModel whyChooseUs;
  final StyleShowcaseModel styleShowcase;

  const SalonSettingsModel({
    this.name = 'সেলুন স্টুডিও',
    this.tagline = '',
    this.phone = '',
    this.address = '',
    this.mapUrl = '',
    this.status = 'open',
    this.breakNote = '',
    this.coverUrl = '',
    this.coverPublicId = '',
    this.facilities = const [],
    this.gallery = const [],
    this.schedule = const [],
    this.footer = const FooterSettingsModel(),
    this.whyChooseUs = const WhyChooseUsModel(),
    this.styleShowcase = const StyleShowcaseModel(),
  });

  factory SalonSettingsModel.fromJson(Map<String, dynamic> json) {
    return SalonSettingsModel(
      name: JsonParser.asString(json['name'], 'সেলুন স্টুডিও'),
      tagline: JsonParser.asString(json['tagline']),
      phone: JsonParser.asString(json['phone']),
      address: JsonParser.asString(json['address']),
      mapUrl: JsonParser.asString(json['mapUrl']),
      status: JsonParser.asString(json['status'], 'open'),
      breakNote: JsonParser.asString(json['breakNote']),
      coverUrl: JsonParser.asString(json['coverUrl']),
      coverPublicId: JsonParser.asString(json['coverPublicId']),
      facilities: JsonParser.asStringList(json['facilities']),
      gallery: JsonParser.asList(json['gallery'])
          .map((e) => GalleryImageItem.fromJson(JsonParser.asMap(e)))
          .toList(),
      schedule: JsonParser.asList(json['schedule'])
          .map((e) => ScheduleDayItem.fromJson(JsonParser.asMap(e)))
          .toList(),
      footer: FooterSettingsModel.fromJson(JsonParser.asMap(json['footer'])),
      whyChooseUs: WhyChooseUsModel.fromJson(JsonParser.asMap(json['whyChooseUs'])),
      styleShowcase: StyleShowcaseModel.fromJson(JsonParser.asMap(json['styleShowcase'])),
    );
  }
}
