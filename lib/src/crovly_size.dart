/// Widget size mode for the Crovly captcha widget.
enum CrovlySize {
  /// Normal visible widget.
  normal,

  /// Invisible mode — runs verification silently.
  invisible;

  /// Returns the string value used by the JavaScript widget.
  String toValue() {
    switch (this) {
      case CrovlySize.normal:
        return 'normal';
      case CrovlySize.invisible:
        return 'invisible';
    }
  }
}
