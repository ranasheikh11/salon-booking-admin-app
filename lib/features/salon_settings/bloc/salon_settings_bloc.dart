import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/salon_settings_repository.dart';
import 'salon_settings_event.dart';
import 'salon_settings_state.dart';

class SalonSettingsBloc extends Bloc<SalonSettingsEvent, SalonSettingsState> {
  final SalonSettingsRepository _repo;

  SalonSettingsBloc(this._repo) : super(const SalonSettingsState()) {
    on<SalonSettingsFetched>(_onFetch);
    on<SalonStatusChanged>(_onStatusChange);
    on<SalonSettingsUpdated>(_onUpdate);
    on<SalonGalleryAdded>(_onAddGallery);
    on<SalonGalleryRemoved>(_onRemoveGallery);
  }

  Future<void> _onFetch(SalonSettingsFetched event, Emitter<SalonSettingsState> emit) async {
    if (state.salon == null) emit(state.copyWith(viewStatus: SalonViewStatus.loading));
    final res = await _repo.getSalon();
    if (!res.success || res.data == null) {
      emit(state.copyWith(viewStatus: SalonViewStatus.failure, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(viewStatus: SalonViewStatus.success, salon: res.data));
  }

  Future<void> _onStatusChange(SalonStatusChanged event, Emitter<SalonSettingsState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.updateStatus(event.status, breakNote: event.breakNote);
    if (!res.success || res.data == null) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, salon: res.data, message: 'সেলুনের স্ট্যাটাস আপডেট হয়েছে'));
  }

  Future<void> _onUpdate(SalonSettingsUpdated event, Emitter<SalonSettingsState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.updateSalon(event.payload);
    if (!res.success || res.data == null) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, salon: res.data, message: 'সেটিংস সেভ হয়েছে'));
  }

  Future<void> _onAddGallery(SalonGalleryAdded event, Emitter<SalonSettingsState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.addGalleryImage(
      url: event.url,
      publicId: event.publicId,
      caption: event.caption,
    );
    if (!res.success || res.data == null) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, salon: res.data, message: 'গ্যালারিতে ছবি যোগ হয়েছে'));
  }

  Future<void> _onRemoveGallery(SalonGalleryRemoved event, Emitter<SalonSettingsState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.removeGalleryImage(event.publicId);
    if (!res.success || res.data == null) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, salon: res.data, message: 'গ্যালারি থেকে ছবি মুছে ফেলা হয়েছে'));
  }
}
