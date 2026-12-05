import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/book_cubit.dart';
import '../cubits/loan_cubit.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/theme_cubit.dart';

class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<BookCubit>().state;
    final offline =
        !context.watch<ConnectivityCubit>().state || state.isOffline;
    final dark = context.watch<ThemeCubit>().isDark;
    final sync = state.lastSync?.toLocal();
    final time = sync == null
        ? 'belum ada'
        : '${sync.day}/${sync.month} ${sync.hour.toString().padLeft(2, '0')}:${sync.minute.toString().padLeft(2, '0')}';
    final color = offline
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 8, 8),
      child: Row(
        children: [
          Icon(
            offline ? Icons.cloud_off : Icons.cloud_done,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              state.syncing
                  ? 'Menyinkronkan...'
                  : '${offline ? 'Offline • cache' : 'Online • sinkron'} $time',
              style: TextStyle(color: color, fontSize: 12),
            ),
          ),
          IconButton(
            tooltip: 'Sinkronkan sekarang',
            onPressed: state.syncing
                ? null
                : () async {
                    await context.read<BookCubit>().syncBooks(notify: true);
                    if (context.mounted &&
                        context.read<AuthCubit>().state.user != null) {
                      await context.read<LoanCubit>().loadLoans();
                    }
                  },
            icon: const Icon(Icons.sync),
          ),
          IconButton(
            tooltip: dark ? 'Mode terang' : 'Mode gelap',
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
    );
  }
}
