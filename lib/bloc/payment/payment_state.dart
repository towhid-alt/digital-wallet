part of 'payment_bloc.dart';

sealed class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object> get props => [];
}

final class PaymentInitial extends PaymentState {}

final class PaymentUpdating extends PaymentState {}

final class PaymentUpdated extends PaymentState {}

final class PaymentUpdateError extends PaymentState {}

final class PaymentsFetched extends PaymentState {
  final List<dynamic> payments;

  const PaymentsFetched({required this.payments});

  @override
  List<Object> get props => [payments];
}

final class PaymentsLoading extends PaymentState {}

final class PaymentsError extends PaymentState {}