part of 'owes_bloc.dart';

sealed class OwesState extends Equatable {
  const OwesState();

  @override
  List<Object> get props => [];
}

final class OwesInitial extends OwesState {}

final class OwesLoading extends OwesState {}

final class OwesLoaded extends OwesState {
  final List<dynamic> owes;
  final num totalAmount;
  final num plusAmount;

  const OwesLoaded({required this.owes, required this.totalAmount, required this.plusAmount});

  @override
  List<Object> get props => [owes, totalAmount, plusAmount];
}

final class OwesError extends OwesState {
  final String message;

  const OwesError({required this.message});

  @override
  List<Object> get props => [message];
}
