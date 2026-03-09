import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'crovly_theme.dart';
import 'crovly_size.dart';

/// A Flutter widget that renders the Crovly captcha inside a WebView.
///
/// The widget loads `get.crovly.com/widget.js` in a lightweight HTML page
/// and bridges verification events (token, error, expiry) back to Dart
/// via JavaScript channels.
///
/// ```dart
/// CrovlyCaptcha(
///   siteKey: 'crvl_site_xxx',
///   theme: CrovlyTheme.dark,
///   onVerify: (token) {
///     print('Verified: $token');
///   },
/// )
/// ```
class CrovlyCaptcha extends StatefulWidget {
  /// Your site key from the Crovly dashboard.
  final String siteKey;

  /// Color theme. Defaults to [CrovlyTheme.auto].
  final CrovlyTheme theme;

  /// Widget size mode. Defaults to [CrovlySize.normal].
  final CrovlySize size;

  /// Language code (e.g. "en", "tr", "ar"). When null, the widget
  /// auto-detects the browser/system language.
  final String? lang;

  /// Called when verification succeeds with the token string.
  final void Function(String token)? onVerify;

  /// Called when verification fails with an error code and message.
  final void Function(String code, String message)? onError;

  /// Called when the token expires and a refresh cycle begins.
  final VoidCallback? onExpire;

  /// Base URL for the Crovly API / widget script CDN.
  /// Defaults to `https://get.crovly.com`.
  final String apiUrl;

  /// Fixed width of the widget. Defaults to `double.infinity`.
  final double width;

  /// Fixed height of the widget. Defaults to `65`.
  final double height;

  /// Optional decoration applied to the outer container.
  final BoxDecoration? decoration;

  /// Creates a Crovly captcha widget.
  const CrovlyCaptcha({
    super.key,
    required this.siteKey,
    this.theme = CrovlyTheme.auto,
    this.size = CrovlySize.normal,
    this.lang,
    this.onVerify,
    this.onError,
    this.onExpire,
    this.apiUrl = 'https://get.crovly.com',
    this.width = double.infinity,
    this.height = 65,
    this.decoration,
  });

  @override
  State<CrovlyCaptcha> createState() => _CrovlyCaptchaState();
}

class _CrovlyCaptchaState extends State<CrovlyCaptcha> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'CrovlyVerify',
        onMessageReceived: (message) {
          widget.onVerify?.call(message.message);
        },
      )
      ..addJavaScriptChannel(
        'CrovlyError',
        onMessageReceived: (message) {
          final parts = message.message.split('|');
          final code = parts.isNotEmpty ? parts[0] : 'UNKNOWN';
          final msg = parts.length > 1 ? parts[1] : 'Unknown error';
          widget.onError?.call(code, msg);
        },
      )
      ..addJavaScriptChannel(
        'CrovlyExpire',
        onMessageReceived: (message) {
          widget.onExpire?.call();
        },
      )
      ..loadHtmlString(_buildHtml());
  }

  @override
  void didUpdateWidget(covariant CrovlyCaptcha oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.siteKey != widget.siteKey ||
        oldWidget.theme != widget.theme ||
        oldWidget.size != widget.size ||
        oldWidget.lang != widget.lang ||
        oldWidget.apiUrl != widget.apiUrl) {
      _controller.loadHtmlString(_buildHtml());
    }
  }

  String _buildHtml() {
    final scriptUrl = '${widget.apiUrl}/widget.js';
    final langAttr =
        widget.lang != null ? "lang: '${_escape(widget.lang!)}', " : '';

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { background: transparent; overflow: hidden; }
    #crovly-captcha { width: 100%; }
  </style>
</head>
<body>
  <div id="crovly-captcha"></div>
  <script src="${_escape(scriptUrl)}"></script>
  <script>
    (function() {
      function init() {
        if (typeof window.Crovly === 'undefined') {
          setTimeout(init, 50);
          return;
        }

        var crovly = window.Crovly.default || window.Crovly;
        var render = crovly.render || (crovly.CrovlyWidget && crovly.CrovlyWidget.render);

        if (!render) {
          CrovlyError.postMessage('UNKNOWN|Crovly render function not found');
          return;
        }

        render('#crovly-captcha', {
          siteKey: '${_escape(widget.siteKey)}',
          theme: '${widget.theme.toValue()}',
          size: '${widget.size.toValue()}',
          ${langAttr}onVerify: function(token) {
            CrovlyVerify.postMessage(token);
          },
          onError: function(code, message) {
            CrovlyError.postMessage(code + '|' + message);
          },
          onExpire: function() {
            CrovlyExpire.postMessage('expired');
          }
        });
      }

      if (document.readyState === 'complete') {
        init();
      } else {
        window.addEventListener('load', init);
      }
    })();
  </script>
</body>
</html>
''';
  }

  /// Escapes a string for safe inclusion in HTML/JS.
  static String _escape(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll("'", "\\'")
        .replaceAll('"', '&quot;');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: widget.decoration,
      clipBehavior:
          widget.decoration != null ? Clip.hardEdge : Clip.none,
      child: WebViewWidget(controller: _controller),
    );
  }
}
