import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/barber_repository.dart';
import 'barber_event.dart';
import 'barber_state.dart';

class BarberBloc extends Bloc<BarberEvent, BarberState> {
  final BarberRepository _repo;

  BarberBloc(this._repo) : super(const BarberState()) {
    on<BarbersFetched>(_onFetch);
    on<BarberSaved>(_onSave);
    on<BarberDutyUpdated>(_onDutyUpdate);
    on<BarberDeleted>(_onDelete);
  }

  Future<void> _onFetch(BarbersFetched event, Emitter<BarberState> emit) async {
    if (state.barbers.isEmpty) emit(state.copyWith(status: BarberStatus.loading));
    final res = await _repo.listBarbers();
    if (!res.success) {
      emit(state.copyWith(status: BarberStatus.failure, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(status: BarberStatus.success, barbers: res.data ?? const []));
  }

  Future<void> _onSave(BarberSaved event, Emitter<BarberState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = event.id == null
        ? await _repo.createBarber(event.payload)
        : await _repo.updateBarber(event.id!, event.payload);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(
      actionLoading: false,
      message: event.id == null ? 'নতুন স্টাইলিস্ট যোগ হয়েছে' : 'তথ্য আপডেট হয়েছে',
    ));
    add(const BarbersFetched());
  }

  Future<void> _onDutyUpdate(BarberDutyUpdated event, Emitter<BarberState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.updateDutyStatus(event.id, event.dutyStatus);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'ডিউটি স্ট্যাটাস আপডেট হয়েছে'));
    add(const BarbersFetched());
  }

  Future<void> _onDelete(BarberDeleted event, Emitter<BarberState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.deleteBarber(event.id);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'স্টাইলিস্ট ডিলিট করা হয়েছে'));
    add(const BarbersFetched());
  }
}
