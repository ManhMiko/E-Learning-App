import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLanguage { vietnamese, english }

class LanguageState {
  final AppLanguage language;
  final Locale locale;

  const LanguageState({this.language = AppLanguage.vietnamese, this.locale = const Locale('vi', 'VN')});

  LanguageState copyWith({AppLanguage? language, Locale? locale}) {
    return LanguageState(
      language: language ?? this.language,
      locale: locale ?? this.locale,
    );
  }
}

class LanguageNotifier extends StateNotifier<LanguageState> {
  LanguageNotifier() : super(const LanguageState());

  void setLanguage(AppLanguage language) {
    switch (language) {
      case AppLanguage.vietnamese:
        state = state.copyWith(language: language, locale: const Locale('vi', 'VN'));
        break;
      case AppLanguage.english:
        state = state.copyWith(language: language, locale: const Locale('en', 'US'));
        break;
    }
  }

  void toggleLanguage() {
    if (state.language == AppLanguage.vietnamese) {
      setLanguage(AppLanguage.english);
    } else {
      setLanguage(AppLanguage.vietnamese);
    }
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, LanguageState>((ref) {
  return LanguageNotifier();
});
