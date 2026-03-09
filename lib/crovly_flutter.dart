/// Official Flutter SDK for Crovly — privacy-first, Proof of Work captcha.
///
/// Provides a [CrovlyCaptcha] widget that renders the Crovly captcha
/// inside a WebView and bridges verification events back to Dart.
///
/// ```dart
/// import 'package:crovly_flutter/crovly_flutter.dart';
///
/// CrovlyCaptcha(
///   siteKey: 'crvl_site_xxx',
///   onVerify: (token) => print('Token: $token'),
/// )
/// ```
library crovly_flutter;

export 'src/crovly_captcha.dart';
export 'src/crovly_theme.dart';
export 'src/crovly_size.dart';
