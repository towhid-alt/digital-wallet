part of 'owes_bloc.dart';

sealed class OwesEvent extends Equatable {
  const OwesEvent();

  @override
  List<Object> get props => [];
}

class FetchOwesEvent extends OwesEvent {
  final String currentUserId;

  const FetchOwesEvent({required this.currentUserId});

  @override
  List<Object> get props => [currentUserId];
}

