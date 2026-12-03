import 'package:flutter/material.dart';

import '../config/app_theme.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();
void showMessage(String text, {bool isError = false}) {
  messengerKey.currentState?.hideCurrentSnackBar();
  messengerKey.currentState?.showSnackBar(
    SnackBar(
      content: Text(text, key: const Key('snackbar-message')),
      backgroundColor: isError ? AppColors.danger : AppColors.success,
      duration: const Duration(seconds: 5),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

String today() => DateTime.now().toIso8601String().split('T').first;
