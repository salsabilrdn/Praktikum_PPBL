import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/local_storage.dart';
class ThemeCubit extends Cubit<ThemeMode>{
  final LocalStorage storage;
  ThemeCubit(this.storage):super(storage.getDark()?ThemeMode.dark:ThemeMode.light);
  Future<void> toggle() async {final dark=state!=ThemeMode.dark;await storage.saveTheme(dark);emit(dark?ThemeMode.dark:ThemeMode.light);}
}
