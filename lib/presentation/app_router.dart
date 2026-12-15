import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:digital_wallet/screens/chatHome.dart';
import 'package:digital_wallet/screens/chatScreen.dart';
import 'package:digital_wallet/screens/friendRequest.dart';
import 'package:digital_wallet/screens/homeScreen.dart';
import 'package:digital_wallet/screens/loginScreen.dart';
import 'package:digital_wallet/screens/owesScreen.dart';
import 'package:digital_wallet/screens/signUpScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRouter {
  Route onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/signUp':
      return MaterialPageRoute(builder: (_) => const Signupscreen());
      case '/':
        return MaterialPageRoute(builder: (_) => const _AuthGate());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/home':
        final args = settings.arguments;
        final currentUser = args is Map && args['currentUser'] is String
            ? args['currentUser'] as String
            : '';

        return MaterialPageRoute(
          builder: (_) => HomeScreen(currentUser: currentUser),
        );
      case '/chatHome':
        return MaterialPageRoute(builder: (_) => const chatHomeScreen());
      case '/friendRequest':
        return MaterialPageRoute(builder: (_) => const requestScreen());

      case '/chat':
        final args = settings.arguments as Map<String, dynamic>;
        final receiverId = args['receiverId'] ?? '';
        final receiverName = args['receiverName'] ?? '';
        final currentUserId = args['currentUserId'] ?? '';

        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            currentUserId: currentUserId,
            receiverId: receiverId,
            receiverName: receiverName,
          ),
        );

      case '/owes':
        final args = settings.arguments as Map<String, dynamic>;
        final currentUserId = args['currentUserId'] ?? '';

        return MaterialPageRoute(
          builder: (_) => OwesScreen(currentUserId: currentUserId),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                'No route defined for ${settings.name}',
                style: TextStyle(color: Colors.black, fontSize: 30),
              ),
            ),
          ),
        );
    }
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          print('🫀Current user id from AuthGate: ${state.userId}');
          return HomeScreen(currentUser: state.userId);
        }
        if (state is AuthError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Go to login'),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is AuthUnauthenticated) {
          return const Signupscreen();
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
