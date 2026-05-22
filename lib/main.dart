import 'package:connect_all_mobile/core/injection/di.dart';
import 'package:connect_all_mobile/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:connect_all_mobile/feature/auth/presentation/pages/login_page.dart';
import 'package:connect_all_mobile/feature/auth/presentation/pages/register_page.dart';
import 'package:connect_all_mobile/feature/home/presentation/bloc/conversation_bloc.dart';
import 'package:connect_all_mobile/feature/home/presentation/bloc/message_bloc.dart';
import 'package:connect_all_mobile/feature/home/presentation/pages/tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies(); // register all GetIt dependencies
  // In your main.dart or splash screen
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>()..add(const AppStarted()),
        ),
        BlocProvider<ConversationBloc>(create: (_) => sl<ConversationBloc>()),
        BlocProvider<MessageBloc>(create: (_) => sl<MessageBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          // When user logs out, navigate back to login
          if (state is AuthInitial) {
            navigatorKey.currentState?.popUntil((route) => route.isFirst);
          }
        },
        child: MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Connect All',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFF0A0A0F),
          ),
          routes: {
            '/register': (_) => const RegisterPage(),
            '/home': (_) => const Tabs(),
          },
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) => _resolveHome(state),
          ),
        ),
      ),
    );
  }

  Widget _resolveHome(AuthState state) {
    if (state is AuthAuthenticated || state is AuthSuccess) {
      return const Tabs(); // ← has token → go home
    }
    if (state is AuthInitial || state is AuthFailure) {
      return const LoginPage(); // ← no token → go login
    }
    // AuthLoading — show splash while checking storage
    return const Scaffold(
      backgroundColor: Color(0xFF0A0A0F),
      body: Center(child: CircularProgressIndicator(color: Color(0xFF7B7FF6))),
    );
  }
}
