import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/book_state.dart';
import '../models/book.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';

// Test integration may supply a real fixture through the same picking path.
class CoverPicker {
  static Future<UploadFile?> Function()? overridePick;
  static Future<UploadFile?> pick() async {
    if (overridePick != null) return overridePick!();
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return UploadFile(file.name, await file.readAsBytes());
  }
}

class BookFormPage extends StatefulWidget {
  final Book? book;
  const BookFormPage({super.key, this.book});
  @override
  State<BookFormPage> createState() => _BookFormPageState();
}

class _BookFormPageState extends State<BookFormPage> {
  final judul = TextEditingController(),
      penulis = TextEditingController(),
      penerbit = TextEditingController(),
      tahun = TextEditingController(),
      stok = TextEditingController();
  UploadFile? cover;
  @override
  void initState() {
    super.initState();
    final b = widget.book;
    if (b != null) {
      judul.text = b.judul;
      penulis.text = b.penulis;
      penerbit.text = b.penerbit;
      tahun.text = '${b.tahunTerbit}';
      stok.text = '${b.stok}';
    }
  }

  @override
  void dispose() {
    for (final c in [judul, penulis, penerbit, tahun, stok]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pick() async {
    try {
      final file = await CoverPicker.pick();
      if (file == null || !mounted) return;
      if (file.validationError != null) {
        showMessage(file.validationError!, isError: true);
        return;
      }
      setState(() => cover = file);
    } catch (e) {
      showMessage('File tidak dapat dibuka: $e', isError: true);
    }
  }

  Future<void> save() async {
    FocusScope.of(context).unfocus();
    final ok = await context.read<BookCubit>().save(
      {
        'judul': judul.text.trim(),
        'penulis': penulis.text.trim(),
        'penerbit': penerbit.text.trim(),
        'tahun_terbit': tahun.text.trim(),
        'stok': stok.text.trim(),
      },
      id: widget.book?.id,
      cover: cover,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.book == null ? 'Tambah Buku' : 'Ubah Buku'),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Informasi Buku',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 22),
              AppTextField(
                key: const Key('book-title'),
                controller: judul,
                label: 'Judul Buku',
              ),
              AppTextField(
                key: const Key('book-author'),
                controller: penulis,
                label: 'Penulis',
              ),
              AppTextField(
                key: const Key('book-publisher'),
                controller: penerbit,
                label: 'Penerbit',
              ),
              AppTextField(
                key: const Key('book-year'),
                controller: tahun,
                label: 'Tahun Terbit',
                keyboardType: TextInputType.number,
              ),
              AppTextField(
                key: const Key('book-stock'),
                controller: stok,
                label: 'Stok',
                keyboardType: TextInputType.number,
              ),
              const Text(
                'Sampul Buku',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (cover != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    cover!.bytes,
                    height: 180,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Text('Pratinjau tidak dapat dibuka'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  cover!.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ] else if (widget.book?.coverUrl != null) ...[
                Image.network(
                  widget.book!.coverUrl!,
                  height: 140,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.menu_book, size: 60),
                ),
              ],
              OutlinedButton.icon(
                key: const Key('pick-cover'),
                onPressed: pick,
                icon: const Icon(Icons.upload_file),
                label: Text(
                  cover != null || widget.book?.coverUrl != null
                      ? 'Ganti Sampul'
                      : 'Pilih Sampul',
                ),
              ),
              const Text(
                'jpg, jpeg, png • maksimal 2 MB',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
              const SizedBox(height: 26),
              BlocBuilder<BookCubit, BookState>(
                builder: (context, state) => GradientButton(
                  key: const Key('save-book'),
                  label: widget.book == null
                      ? 'Simpan Buku'
                      : 'Simpan Perubahan',
                  loading: state.loading,
                  onPressed: save,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
