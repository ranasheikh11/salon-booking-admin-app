import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/seat_repository.dart';
import 'seat_event.dart';
import 'seat_state.dart';

class SeatBloc extends Bloc<SeatEvent, SeatState> {
  final SeatRepository _repo;

  SeatBloc(this._repo) : super(const SeatState()) {
    on<SeatsFetched>(_onFetch);
    on<SeatCreated>(_onCreate);
    on<SeatStatusUpdated>(_onUpdateStatus);
    on<SeatDeleted>(_onDelete);
  }

  Future<void> _onFetch(SeatsFetched event, Emitter<SeatState> emit) async {
    if (state.seats.isEmpty) emit(state.copyWith(viewStatus: SeatViewStatus.loading));
    final res = await _repo.listSeats();
    if (!res.success) {
      emit(state.copyWith(viewStatus: SeatViewStatus.failure, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(viewStatus: SeatViewStatus.success, seats: res.data ?? const []));
  }

  Future<void> _onCreate(SeatCreated event, Emitter<SeatState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.createSeat(event.payload);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'নতুন সিট যোগ হয়েছে'));
    add(const SeatsFetched());
  }

  Future<void> _onUpdateStatus(SeatStatusUpdated event, Emitter<SeatState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.updateStatus(event.id, event.status);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'সিট স্ট্যাটাস আপডেট হয়েছে'));
    add(const SeatsFetched());
  }

  Future<void> _onDelete(SeatDeleted event, Emitter<SeatState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.deleteSeat(event.id);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'সিট মুছে ফেলা হয়েছে'));
    add(const SeatsFetched());
  }
}
