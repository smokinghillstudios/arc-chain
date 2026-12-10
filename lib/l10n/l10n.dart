import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Atalho `context.l10n`. Sem `AppLocalizations` na árvore (ex.: widgets
/// montados em testes sem os delegates) cai no português, a língua base.
extension L10nX on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      lookupAppLocalizations(const Locale('pt'));
}
