import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/app_theme.dart';
import 'cubits/theme_cubit.dart';
import 'cubits/connectivity_cubit.dart';
import 'services/local_db.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/auth_state.dart';
import 'cubits/book_cubit.dart';
import 'cubits/book_state.dart';
import 'cubits/loan_cubit.dart';
import 'cubits/loan_state.dart';
import 'pages/home_page.dart';
import 'services/api_service.dart';
import 'utils/helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final theme = await ThemeCubit.loadSavedTheme(LocalDb.instance);
  runApp(MyApp(api: ApiService(), initialTheme: theme));
}

class MyApp extends StatelessWidget {
  final ApiService api;
  final ThemeMode initialTheme;
  const MyApp({
    super.key,
    required this.api,
    this.initialTheme = ThemeMode.light,
  });
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ThemeCubit(api.db, initialTheme)),
      BlocProvider(create: (_) => ConnectivityCubit()..startMonitoring()),
      BlocProvider(create: (_) => AuthCubit(api)..checkLogin()),
      BlocProvider(create: (_) => BookCubit(api)..loadBooks()),
      BlocProvider(create: (_) => LoanCubit(api)),
    ],
    child: MultiBlocListener(
      listeners: [
        BlocListener<ConnectivityCubit, bool>(
          listener: (context, online) {
            if (online) {
              context.read<AuthCubit>().checkLogin();
              context.read<BookCubit>().syncBooks();
              context.read<LoanCubit>().loadLoans();
            }
          },
        ),
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (a, b) => a.user?.id != b.user?.id,
          listener: (context, state) {
            context.read<LoanCubit>().clear();
            if (state.user != null) context.read<LoanCubit>().loadLoans();
          },
        ),
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (a, b) => b.message != null,
          listener: (_, s) => showMessage(s.message!, isError: s.isError),
        ),
        BlocListener<BookCubit, BookState>(
          listenWhen: (a, b) => b.message != null,
          listener: (_, s) => showMessage(s.message!, isError: s.isError),
        ),
        BlocListener<LoanCubit, LoanState>(
          listenWhen: (a, b) => b.message != null,
          listener: (_, s) => showMessage(s.message!, isError: s.isError),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp(
          title: 'SiPustaka',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: messengerKey,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          home: const HomePage(),
        ),
      ),
    ),
  );
}
