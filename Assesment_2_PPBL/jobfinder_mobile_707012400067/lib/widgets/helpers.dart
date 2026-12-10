import 'package:flutter/material.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();
void showMessage(String message, {bool error = false}) {
  final messenger = messengerKey.currentState;
  if (messenger == null) return;
  final colors = Theme.of(messenger.context).colorScheme;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(color: error ? colors.onError : colors.onPrimary),
      ),
      backgroundColor: error ? colors.error : colors.primary,
    ),
  );
}

String rupiah(int? amount) {
  if (amount == null) return 'Gaji tidak dicantumkan';
  final text = amount.toString();
  return 'Rp ${text.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';
}

class RetryView extends StatelessWidget {
  final VoidCallback onRetry;
  const RetryView({super.key, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off, size: 48),
        const SizedBox(height: 12),
        const Text('Gagal terhubung ke server'),
        FilledButton(onPressed: onRetry, child: const Text('Coba Lagi')),
      ],
    ),
  );
}

Future<bool> confirmDelete(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus data?'),
        content: const Text('Data yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    ) ??
    false;
