import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../widgets/common.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar Akun')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 22),
          const Icon(
            Icons.person_add_alt_1_rounded,
            size: 68,
            color: AppColors.primary,
          ),
          const SizedBox(height: 18),
          const Text(
            'Bergabung di SiPustaka',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Buat akun untuk mulai meminjam buku',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textGrey),
          ),
          const SizedBox(height: 30),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    key: const Key('register-name'),
                    controller: name,
                    label: 'Nama Lengkap',
                  ),
                  AppTextField(
                    key: const Key('register-email'),
                    controller: email,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AppTextField(
                    key: const Key('register-password'),
                    controller: password,
                    label: 'Password minimal 8 karakter',
                    obscure: true,
                  ),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) => GradientButton(
                      key: const Key('register-submit'),
                      label: 'Daftar',
                      loading: state.loading,
                      onPressed: () async {
                        final ok = await context.read<AuthCubit>().register(
                          name.text.trim(),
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
        ],
      ),
    ),
  );
}
