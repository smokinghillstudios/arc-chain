import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Língua escolhida pelo jogador (botão de idioma da splash). `null` =
/// automático: a língua do aparelho quando houver tradução, senão inglês.
class LocaleSettings {
  LocaleSettings._();

  static const _key = 'arcChainLocale';

  static final ValueNotifier<Locale?> locale = ValueNotifier(null);

  /// Nome de cada língua na própria língua (como aparece na lista).
  static const Map<String, String> nativeNames = {
    'pt': 'Português',
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'de': 'Deutsch',
    'it': 'Italiano',
    'id': 'Bahasa Indonesia',
    'tr': 'Türkçe',
    'vi': 'Tiếng Việt',
    'pl': 'Polski',
    'nl': 'Nederlands',
  };

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_key);
      locale.value = code == null ? null : Locale(code);
    } catch (_) {}
  }

  static Future<void> set(Locale? value) async {
    locale.value = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value == null) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, value.languageCode);
      }
    } catch (_) {}
  }
}
