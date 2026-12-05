import '../../../core/utils/json_parser.dart';

class WhyChooseUsModel {
  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
  final String imageUrl;
  final String imagePublicId;
  final String quoteTitle;
  final String quoteHighlight;

  const WhyChooseUsModel({
    this.badge = 'আমাদের বৈশিষ্ট্য',
    this.title = 'কেন আমাদের বেছে নেবেন',
    this.description = '',
    this.highlights = const [],
    this.imageUrl = '',
    this.imagePublicId = '',
    this.quoteTitle = 'শুধু হেয়ার কাট নয় —',
    this.quoteHighlight = 'এটি আপনার পার্সোনাল স্টাইল।',
  });

  factory WhyChooseUsModel.fromJson(Map<String, dynamic> json) {
    return WhyChooseUsModel(
      badge: JsonParser.asString(json['badge'], 'আমাদের বৈশিষ্ট্য'),
      title: JsonParser.asString(json['title'], 'কেন আমাদের বেছে নেবেন'),
      description: JsonParser.asString(json['description']),
      highlights: JsonParser.asStringList(json['highlights']),
      imageUrl: JsonParser.asString(json['imageUrl']),
      imagePublicId: JsonParser.asString(json['imagePublicId']),
      quoteTitle: JsonParser.asString(json['quoteTitle'], 'শুধু হেয়ার কাট নয় —'),
      quoteHighlight: JsonParser.asString(json['quoteHighlight'], 'এটি আপনার পার্সোনাল স্টাইল।'),
    );
  }
}

class StyleShowcaseModel {
  final String title;
  final String subtitle;

  const StyleShowcaseModel({
    this.title = 'স্টাইল ও গ্যালারি',
    this.subtitle = 'প্রতিটি হেয়ার কাটেই থাকে নিখুঁত গল্প — আপনার পছন্দের লুক দেখে নিন',
  });

  factory StyleShowcaseModel.fromJson(Map<String, dynamic> json) {
    return StyleShowcaseModel(
      title: JsonParser.asString(json['title'], 'স্টাইল ও গ্যালারি'),
      subtitle: JsonParser.asString(json['subtitle'], 'প্রতিটি হেয়ার কাটেই থাকে নিখুঁত গল্প — আপনার পছন্দের লুক দেখে নিন'),
    );
  }
}
