import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/service_repository.dart';
import 'service_event.dart';
import 'service_state.dart';

class ServiceBloc extends Bloc<ServiceEvent, ServiceState> {
  final ServiceRepository _repo;

  ServiceBloc(this._repo) : super(const ServiceState()) {
    on<ServicesFetched>(_onFetch);
    on<ServiceSaved>(_onSave);
    on<ServiceToggled>(_onToggle);
    on<ServiceDeleted>(_onDelete);
  }

  Future<void> _onFetch(ServicesFetched event, Emitter<ServiceState> emit) async {
    if (state.services.isEmpty) emit(state.copyWith(viewStatus: ServiceViewStatus.loading));
    final res = await _repo.listServices();
    if (!res.success) {
      emit(state.copyWith(viewStatus: ServiceViewStatus.failure, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(viewStatus: ServiceViewStatus.success, services: res.data ?? const []));
  }

  Future<void> _onSave(ServiceSaved event, Emitter<ServiceState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = event.id == null
        ? await _repo.createService(event.payload)
        : await _repo.updateService(event.id!, event.payload);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(
      actionLoading: false,
      message: event.id == null ? 'নতুন সার্ভিস যোগ হয়েছে' : 'সার্ভিস আপডেট হয়েছে',
    ));
    add(const ServicesFetched());
  }

  Future<void> _onToggle(ServiceToggled event, Emitter<ServiceState> emit) async {
    emit(state.copyWith(togglingId: event.id));
    final res = await _repo.toggleService(event.id);
    if (!res.success) {
      emit(state.copyWith(togglingId: '', errorMessage: res.message));
      return;
    }
    final updated = res.data;
    final nextList = updated == null
        ? state.services
        : state.services.map((s) => s.id == updated.id ? updated : s).toList();
    emit(state.copyWith(
      togglingId: '',
      services: nextList,
      message: 'সার্ভিস স্ট্যাটাস পরিবর্তন হয়েছে',
    ));
  }

  Future<void> _onDelete(ServiceDeleted event, Emitter<ServiceState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.deleteService(event.id);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'সার্ভিস ডিলিট করা হয়েছে'));
    add(const ServicesFetched());
  }
}
