/// Color theme for the Crovly captcha widget.
enum CrovlyTheme {
  /// Light theme.
  light,

  /// Dark theme.
  dark,

  /// Follows the system's preferred color scheme.
  auto;

  /// Returns the string value used by the JavaScript widget.
  String toValue() {
    switch (this) {
      case CrovlyTheme.light:
        return 'light';
      case CrovlyTheme.dark:
        return 'dark';
      case CrovlyTheme.auto:
        return 'auto';
    }
  }
}
