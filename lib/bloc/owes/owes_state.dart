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

  const OwesLoaded({required this.owes});

  @override
  List<Object> get props => [owes];
}

final class OwesError extends OwesState {
  final String message;

  const OwesError({required this.message});

  @override
  List<Object> get props => [message];
}