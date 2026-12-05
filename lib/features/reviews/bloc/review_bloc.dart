import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/review_model.dart';
import '../data/review_repository.dart';

abstract class ReviewEvent extends Equatable {
  const ReviewEvent();
  @override
  List<Object?> get props => [];
}

class ReviewsFetched extends ReviewEvent {
  const ReviewsFetched();
}

class ReviewToggled extends ReviewEvent {
  final String id;
  const ReviewToggled(this.id);
  @override
  List<Object?> get props => [id];
}

class ReviewDeleted extends ReviewEvent {
  final String id;
  const ReviewDeleted(this.id);
  @override
  List<Object?> get props => [id];
}

enum ReviewViewStatus { initial, loading, success, failure }

class ReviewState extends Equatable {
  final ReviewViewStatus viewStatus;
  final List<ReviewModel> reviews;
  final String message;
  final String errorMessage;

  const ReviewState({
    this.viewStatus = ReviewViewStatus.initial,
    this.reviews = const [],
    this.message = '',
    this.errorMessage = '',
  });

  ReviewState copyWith({
    ReviewViewStatus? viewStatus,
    List<ReviewModel>? reviews,
    String? message,
    String? errorMessage,
  }) {
    return ReviewState(
      viewStatus: viewStatus ?? this.viewStatus,
      reviews: reviews ?? this.reviews,
      message: message ?? '',
      errorMessage: errorMessage ?? '',
    );
  }

  @override
  List<Object?> get props => [viewStatus, reviews, message, errorMessage];
}

class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final ReviewRepository _repo;

  ReviewBloc(this._repo) : super(const ReviewState()) {
    on<ReviewsFetched>(_onFetch);
    on<ReviewToggled>(_onToggle);
    on<ReviewDeleted>(_onDelete);
  }

  Future<void> _onFetch(ReviewsFetched event, Emitter<ReviewState> emit) async {
    if (state.reviews.isEmpty) emit(state.copyWith(viewStatus: ReviewViewStatus.loading));
    final res = await _repo.listAdminReviews();
    if (!res.success) {
      emit(state.copyWith(viewStatus: ReviewViewStatus.failure, errorMessage: res.message));
      return;
    }
    emit(state.copyWith(viewStatus: ReviewViewStatus.success, reviews: res.data ?? const []));
  }

  Future<void> _onToggle(ReviewToggled event, Emitter<ReviewState> emit) async {
    final res = await _repo.toggleVisibility(event.id);
    if (!res.success) {
      emit(state.copyWith(errorMessage: res.message));
      return;
    }
    emit(state.copyWith(message: 'রিভিউ স্ট্যাটাস পরিবর্তন হয়েছে'));
    add(const ReviewsFetched());
  }

  Future<void> _onDelete(ReviewDeleted event, Emitter<ReviewState> emit) async {
    final res = await _repo.deleteReview(event.id);
    if (!res.success) {
      emit(state.copyWith(errorMessage: res.message));
      return;
    }
    emit(state.copyWith(message: 'রিভিউ ডিলিট করা হয়েছে'));
    add(const ReviewsFetched());
  }
}
