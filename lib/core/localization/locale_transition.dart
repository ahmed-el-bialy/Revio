import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../app_cubit/app_cubit.dart';

/// Keeps EasyLocalization aligned with the persisted language preference and
/// plays a short fade when the visible locale changes.
///
/// The fade wraps the existing [Navigator] child without inserting a keyed
/// subtree, so navigation and element state are not recreated.
class LocaleTransition extends StatefulWidget {
  const LocaleTransition({super.key, required this.child});

  final Widget child;

  @override
  State<LocaleTransition> createState() => _LocaleTransitionState();
}

class _LocaleTransitionState extends State<LocaleTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _fadeController,
    curve: Curves.easeOutCubic,
  );
  Locale? _lastLocale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        _applyLanguageMode(context.read<AppCubit>().state.languageMode),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale;
    if (_lastLocale != null &&
        _lastLocale!.languageCode != locale.languageCode) {
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (reduceMotion) {
        _fadeController.value = 1;
      } else {
        _fadeController.forward(from: 0);
      }
    }
    _lastLocale = locale;
  }

  Future<void> _applyLanguageMode(AppLanguageMode mode) async {
    if (!mounted) return;
    switch (mode) {
      case AppLanguageMode.system:
        await context.resetLocale();
      case AppLanguageMode.english:
        await context.setLocale(const Locale('en'));
      case AppLanguageMode.arabic:
        await context.setLocale(const Locale('ar'));
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppCubit, AppState>(
      listenWhen: (previous, next) =>
          previous.languageMode != next.languageMode,
      listener: (context, state) {
        unawaited(_applyLanguageMode(state.languageMode));
      },
      child: FadeTransition(opacity: _opacity, child: widget.child),
    );
  }
}
