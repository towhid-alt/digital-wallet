import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;

part 'owes_event.dart';
part 'owes_state.dart';

class OwesBloc extends Bloc<OwesEvent, OwesState> {
  final OweService _oweService;
  List owes = [];
  OwesBloc({required this._oweService}) : super(OwesInitial()) {
    on<FetchOwesEvent>(_onFetchOwes);
  }

  Future<void> _onFetchOwes(
    FetchOwesEvent event,
    Emitter<OwesState> emit,
  ) async {
    emit(OwesLoading());

    final response = await _oweService.fetchOwes(
      currentUserId: event.currentUserId,
    );

    if (response['success'] == true) {
      final userId= int.tryParse(event.currentUserId);
       owes = response['owes'];

      //final oweMaps = owes.whereType<Map>().toList();
      final List owesFromCurrentUser = owes
      .where((owe) => owe['senderId'] == userId)
      .toList();

      final List owesToCurrentUser = owes
      .where((owe) => owe['receiverId'] == userId)
      .toList();

      num sumAmounts(Iterable<dynamic> records) {
        return records.fold<num>(
          0,
          (total, owe) =>
              total + (num.tryParse(owe['amount']?.toString() ?? '') ?? 0),
        );
      }
      
      emit(
        OwesLoaded(
          owes: owesToCurrentUser.toList(),
          totalAmount: sumAmounts(owesToCurrentUser),
          plusAmount: sumAmounts(owesFromCurrentUser),
        ),
      );
    } else {
      emit(
        OwesError(
          message: response['message']?.toString() ?? 'Error fetching owes',
        ),
      );
    }
  }
}

class OweService {
  final String baseUrl;

  OweService({required this.baseUrl});

  Future<Map<String, dynamic>> fetchOwes({
    required String currentUserId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/owes/fetch'),
        headers: {
          'Content-Type': 'application/json',
          if (AuthService.accessToken != null)
            'Authorization': 'Bearer ${AuthService.accessToken}',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return {'success': true, 'owes': data};
        }
        return {'success': false, 'message': 'Invalid owes response'};
      } else {
        final data = jsonDecode(response.body);
        final message = data is Map<String, dynamic>
            ? data['message']?.toString()
            : null;
        return {'success': false, 'message': message ?? 'Error fetching owes'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error fetching owes: $e'};
    }
  }
}
