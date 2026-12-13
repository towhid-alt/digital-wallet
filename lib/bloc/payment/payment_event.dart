part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object> get props => [];
}

class UpdateOweStatus extends PaymentEvent {
  final String oweStatus;
  final String paymentStatus;
  final int oweId;

  const UpdateOweStatus({required this.oweId, required this.oweStatus, required this.paymentStatus});

  @override
  List<Object> get props => [oweStatus, oweId, paymentStatus];
}


class FetchPayments extends PaymentEvent {
  
}