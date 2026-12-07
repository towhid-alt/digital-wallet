import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:digital_wallet/bloc/chat/chat_bloc.dart';
import 'package:digital_wallet/bloc/fetchFriends/friends_bloc.dart';
import 'package:digital_wallet/bloc/friendRequests/friend_request_bloc.dart';
import 'package:digital_wallet/bloc/owes/owes_bloc.dart';
import 'package:digital_wallet/bloc/payment/payment_bloc.dart';
import 'package:digital_wallet/presentation/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:digital_wallet/confiq/appConfigue.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final String serverUrl = AppConfig.baseUrl;
  MyApp({super.key});
  final AppRouter _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc(authService: AuthService(baseUrl: serverUrl),
           
        ),
        ),

        BlocProvider(create: (context) => FriendRequestBloc(fetchService: FetchService(baseurl: serverUrl))),

        BlocProvider(create: (context) => FriendsBloc(fetchFriendsService: FetchFriendsService(baseurl: serverUrl))),

        BlocProvider(create: (context) => ChatBloc(chatService: ChatService(baseurl: serverUrl))),

        BlocProvider(create: (context) => OwesBloc(oweService: OweService(baseUrl: serverUrl))),

        BlocProvider(create: (context) => PaymentBloc(paymentService: PaymentService(baseUrl: serverUrl))),

      ],
      child: MaterialApp(
        title: 'Digital wallet',
        debugShowCheckedModeBanner: false,
        onGenerateRoute: _appRouter.onGenerateRoute,
        initialRoute: '/',
      ),
    );
  }
}