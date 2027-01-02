part of 'app_cubit.dart';

sealed class AppState {
  const AppState({required this.themeMode});

  final ThemeMode themeMode;
}

final class AppInitial extends AppState {
  const AppInitial({required super.themeMode});
}

final class AppThemeChanged extends AppState {
  const AppThemeChanged({required super.themeMode});
}
