import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_theme.dart';
import 'services/api_service.dart';
import 'services/local_storage.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/lowongan_cubit.dart';
import 'cubits/lamaran_cubit.dart';
import 'cubits/theme_cubit.dart';
import 'cubits/connectivity_cubit.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'widgets/helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorage(await SharedPreferences.getInstance());
  runApp(JobFinder(storage: storage));
}

class JobFinder extends StatelessWidget {
  final LocalStorage storage;
  const JobFinder({super.key, required this.storage});
  @override
  Widget build(BuildContext context) {
    final api = ApiService(storage);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(api), lazy: false),
        BlocProvider(create: (_) => LowonganCubit(api), lazy: false),
        BlocProvider(create: (_) => LamaranCubit(api), lazy: false),
        BlocProvider(create: (_) => ThemeCubit(storage)),
        BlocProvider(create: (_) => ConnectivityCubit()),
      ],
      child: const AppShell(),
    );
  }
}

final navigatorKey = GlobalKey<NavigatorState>();

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthCubit>().checkLogin();
      context.read<ConnectivityCubit>().start();
    });
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<AuthCubit, AuthState>(
        listener: (context, s) {
          if (s.message != null) showMessage(s.message!, error: s.error);
          if (s.user == null) {
            context.read<LamaranCubit>().clear();
          }
        },
        listenWhen: (p, c) => p.user?.id != c.user?.id || c.message != null,
      ),
      BlocListener<AuthCubit, AuthState>(
        listenWhen: (p, c) => p.user != null && c.user == null,
        listener: (context, s) {
          navigatorKey.currentState?.popUntil((r) => r.isFirst);
        },
      ),
      BlocListener<AuthCubit, AuthState>(
        listenWhen: (p, c) => p.user?.id != c.user?.id && c.user != null,
        listener: (context, s) {
          context.read<LamaranCubit>().load();
          context.read<LowonganCubit>().load();
        },
      ),
      BlocListener<LowonganCubit, LowonganState>(
        listener: (context, s) {
          if (s.message != null) showMessage(s.message!, error: s.error);
        },
      ),
      BlocListener<LamaranCubit, LamaranState>(
        listener: (context, s) {
          if (s.message != null) showMessage(s.message!, error: s.error);
        },
      ),
      BlocListener<ConnectivityCubit, bool>(
        listener: (context, online) {
          if (online) {
            context.read<AuthCubit>().checkLogin();
            context.read<LowonganCubit>().load(notify: true);
            context.read<LamaranCubit>().load();
          }
        },
      ),
    ],
    child: BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) => MaterialApp(
        navigatorKey: navigatorKey,
        title: 'JobFinder',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, s) {
            if (s.checking)
              return const Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.work_outline, size: 64),
                      SizedBox(height: 16),
                      Text('JobFinder'),
                      CircularProgressIndicator(),
                    ],
                  ),
                ),
              );
            return s.user == null
                ? const LoginPage()
                : HomePage(key: ValueKey(s.user!.id));
          },
        ),
      ),
    ),
  );
}
