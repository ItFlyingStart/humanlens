/// Sizes the player can choose. The device setting wins when it is larger.
enum TextSize {
  device(1),
  large(1.3),
  extraLarge(1.6);

  const TextSize(this.scale);

  final double scale;
}

class AppSettings {
  const AppSettings({
    this.languageCode,
    this.textSize = TextSize.device,
    this.reduceMotion = false,
  });

  /// Languages the app is available in.
  static const languageCodes = ['en', 'nl'];

  /// Null follows the device language.
  final String? languageCode;
  final TextSize textSize;

  /// Adds to the device setting; it cannot turn that off.
  final bool reduceMotion;
}
