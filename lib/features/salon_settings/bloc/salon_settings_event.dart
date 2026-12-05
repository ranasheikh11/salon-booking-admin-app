import 'package:equatable/equatable.dart';

abstract class SalonSettingsEvent extends Equatable {
  const SalonSettingsEvent();
  @override
  List<Object?> get props => [];
}

class SalonSettingsFetched extends SalonSettingsEvent {
  const SalonSettingsFetched();
}

class SalonStatusChanged extends SalonSettingsEvent {
  final String status;
  final String breakNote;
  const SalonStatusChanged({required this.status, this.breakNote = ''});
  @override
  List<Object?> get props => [status, breakNote];
}

class SalonSettingsUpdated extends SalonSettingsEvent {
  final Map<String, dynamic> payload;
  const SalonSettingsUpdated(this.payload);
  @override
  List<Object?> get props => [payload];
}

class SalonGalleryAdded extends SalonSettingsEvent {
  final String url;
  final String publicId;
  final String caption;
  const SalonGalleryAdded({required this.url, required this.publicId, this.caption = ''});
  @override
  List<Object?> get props => [url, publicId, caption];
}

class SalonGalleryRemoved extends SalonSettingsEvent {
  final String publicId;
  const SalonGalleryRemoved(this.publicId);
  @override
  List<Object?> get props => [publicId];
}
