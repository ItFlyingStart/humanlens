import 'package:flutter/widgets.dart';

import '../../domain/game_case.dart';

extension LocalizedTextContext on BuildContext {
  /// Case text in the language the interface is shown in.
  String tr(LocalizedText text) =>
      text.forLanguage(Localizations.localeOf(this).languageCode);
}
