import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;

part 'owes_event.dart';
part 'owes_state.dart';

class OwesBloc extends Bloc<OwesEvent, OwesState> {
  final OweService _oweService;

  OwesBloc({required this._oweService}) : super(OwesInitial()) {
    on<FetchOwesEvent>(_onFetchOwes);
  }

  void _onFetchOwes (
    FetchOwesEvent event,
    Emitter<OwesState> emit,
  ) async {
    final response = await _oweService.fetchOwes(currentUserId: event.currentUserId);
    if(response['success']){
      emit(OwesLoaded(owes: response['owes']));
    } else {
      emit(OwesError(message: response['message']));
    }
  }
}

class OweService {

  final String baseUrl;

  OweService({required this.baseUrl});

  Future <Map<String, dynamic>> fetchOwes({
    required String currentUserId
  }) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/owes/fetch'),
      headers: {
        'Content-Type': 'application/json',
        if(AuthService.accessToken != null)
        'Authorization': 'Bearer ${AuthService.accessToken}',
      });
      if(response.statusCode == 200){
      final List<dynamic> data = jsonDecode(response.body);
      return {'success': true, 'owes': data};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['message']};
      }
    } catch(e){
      return {'succes': false, 'message': "Error fetching owes: $e"};
    }
  }
}
