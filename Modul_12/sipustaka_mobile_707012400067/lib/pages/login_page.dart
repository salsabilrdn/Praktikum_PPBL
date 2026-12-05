import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../widgets/common.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(), password = TextEditingController();
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Login')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 28),
          const Icon(
            Icons.local_library_rounded,
            size: 70,
            color: AppColors.primary,
          ),
          const SizedBox(height: 18),
          const Text(
            'Selamat datang kembali',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Masuk untuk mengelola buku dan peminjaman',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textGrey),
          ),
          const SizedBox(height: 34),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    key: const Key('login-email'),
                    controller: email,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AppTextField(
                    key: const Key('login-password'),
                    controller: password,
                    label: 'Password',
                    obscure: true,
                  ),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) => GradientButton(
                      key: const Key('login-submit'),
                      label: 'Login',
                      loading: state.loading,
                      onPressed: () async {
                        final ok = await context.read<AuthCubit>().login(
                          email.text.trim(),
                          password.text,
                        );
                        if (ok && context.mounted) Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            key: const Key('open-register'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegisterPage()),
            ),
            child: const Text('Belum punya akun? Daftar'),
          ),
        ],
      ),
    ),
  );
}
