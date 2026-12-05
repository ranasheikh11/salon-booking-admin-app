import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/serial_repository.dart';
import 'serial_event.dart';
import 'serial_state.dart';

class SerialBloc extends Bloc<SerialEvent, SerialState> {
  final SerialRepository _repo;

  SerialBloc(this._repo) : super(const SerialState()) {
    on<SerialsFetched>(_onFetched);
    on<WalkInSerialAdded>(_onAddWalkIn);
    on<SerialStatusUpdated>(_onUpdateStatus);
    on<DailySerialsReset>(_onResetDay);
    on<SerialCustomerBlocked>(_onBlockCustomer);
  }

  Future<void> _onFetched(SerialsFetched event, Emitter<SerialState> emit) async {
    final filter = event.statusFilter ?? state.activeFilter;
    if (state.serials.isEmpty) {
      emit(state.copyWith(viewStatus: SerialViewStatus.loading, activeFilter: filter));
    }
    final listRes = await _repo.listSerials(status: filter.isEmpty ? null : filter);
    final sumRes = await _repo.getSummary();

    if (!listRes.success) {
      emit(state.copyWith(
        viewStatus: SerialViewStatus.failure,
        activeFilter: filter,
        errorMessage: listRes.message,
      ));
      return;
    }

    emit(state.copyWith(
      viewStatus: SerialViewStatus.success,
      serials: listRes.data ?? const [],
      summary: sumRes.data ?? state.summary,
      activeFilter: filter,
    ));
  }

  Future<void> _onAddWalkIn(WalkInSerialAdded event, Emitter<SerialState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.addWalkIn(
      customerName: event.customerName,
      customerPhone: event.customerPhone,
      guestCount: event.guestCount,
      serviceIds: event.serviceIds,
      notes: event.notes,
    );
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'ওয়াক-ইন সিরিয়াল যোগ হয়েছে'));
    add(const SerialsFetched());
  }

  Future<void> _onUpdateStatus(SerialStatusUpdated event, Emitter<SerialState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.updateStatus(
      serialId: event.serialId,
      status: event.status,
      assignedSeat: event.assignedSeat,
      assignedBarber: event.assignedBarber,
      paymentMethod: event.paymentMethod,
      paidAmount: event.paidAmount,
    );
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: res.message));
    add(const SerialsFetched());
  }

  Future<void> _onResetDay(DailySerialsReset event, Emitter<SerialState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.resetDay();
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'নতুন দিনের সিরিয়াল #১ থেকে রিসেট হয়েছে'));
    add(const SerialsFetched());
  }

  Future<void> _onBlockCustomer(SerialCustomerBlocked event, Emitter<SerialState> emit) async {
    emit(state.copyWith(actionLoading: true));
    final res = await _repo.blockFromSerial(event.serialId);
    if (!res.success) {
      emit(state.copyWith(actionLoading: false, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(actionLoading: false, message: 'কাস্টমার নম্বর/ডিভাইস ব্লক করা হয়েছে'));
    add(const SerialsFetched());
  }
}
