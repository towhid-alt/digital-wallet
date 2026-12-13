import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bloc/bloc.dart';
import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:equatable/equatable.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentService _paymentService;

  PaymentBloc({required this._paymentService}) : super(PaymentInitial()) {
    on<UpdateOweStatus>(_onUpdateOweEvent);
    on<FetchPayments>(_onFetchPayments);
  }

  Future<void> _onUpdateOweEvent(
    UpdateOweStatus event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentUpdating());
    final response = await _paymentService.updateOwe(
      oweId: event.oweId,
      oweStatus: event.oweStatus,
      paymentStatus: event.paymentStatus,
    );
    if (response['success']) {
      emit(PaymentUpdated());
    } else {
      emit(PaymentUpdateError());
    }
  }

  Future<void> _onFetchPayments(
    FetchPayments event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentsLoading());
    final response = await _paymentService.fetchPayments();
    if (response['success'] == true) {
      emit(PaymentsFetched(payments: response['payments']));
    } else {
      emit(PaymentsError());
    }
  }
}

class PaymentService {
  final String baseUrl;

  PaymentService({required this.baseUrl});

  Future<Map<String, dynamic>> updateOwe({
    required int oweId,
    required String oweStatus,
    required String paymentStatus,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/payments/update'),
        headers: {
          'Content-Type': 'application/json',
          if (AuthService.accessToken != null)
            'Authorization': 'Bearer ${AuthService.accessToken}',
        },
        body: jsonEncode({
          'oweId': oweId,
          'oweStatus': oweStatus,
          'paymentStatus': paymentStatus,
        }),
      );

      if (response.statusCode == 200) {
        return {'success': true, 'messsage': 'update successful'};
      } else {
        return {
          'success': false,
          'message': 'Error updating payment status (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> fetchPayments() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/payments/fetch'),
        headers: {
          'Content-Type': 'application/json',
          if (AuthService.accessToken != null)
            'Authorization': 'Bearer ${AuthService.accessToken}',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'payments': data};
      } else {
        return {'success': false, 'message': 'Invalid response'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error fetching payments'};
    }
  }
}
