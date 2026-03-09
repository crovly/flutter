# Crovly Flutter SDK

Official Flutter SDK for [Crovly](https://crovly.com) — privacy-first, Proof of Work captcha widget.

Renders the Crovly captcha inside a WebView and bridges verification events back to Dart.

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  crovly_flutter: ^1.0.0
```

Then run:

```bash
flutter pub get
```

### Platform Setup

This package uses [webview_flutter](https://pub.dev/packages/webview_flutter). Follow the platform-specific setup:

**Android** — Set minimum SDK version in `android/app/build.gradle`:

```gradle
android {
    defaultConfig {
        minSdkVersion 20
    }
}
```

**iOS** — No additional setup required. WebView works out of the box on iOS 14.0+.

## Quick Start

```dart
import 'package:crovly_flutter/crovly_flutter.dart';

CrovlyCaptcha(
  siteKey: 'crvl_site_xxx',
  onVerify: (token) {
    print('Verified! Token: $token');
    // Send token to your backend for verification
  },
)
```

## Usage

### Basic

```dart
CrovlyCaptcha(
  siteKey: 'crvl_site_xxx',
  onVerify: (token) {
    setState(() => _token = token);
  },
  onError: (code, message) {
    print('Error: $code — $message');
  },
  onExpire: () {
    setState(() => _token = null);
  },
)
```

### With Theme and Size

```dart
CrovlyCaptcha(
  siteKey: 'crvl_site_xxx',
  theme: CrovlyTheme.dark,
  size: CrovlySize.normal,
  lang: 'tr',
  onVerify: (token) => _handleToken(token),
)
```

### Custom Dimensions and Decoration

```dart
CrovlyCaptcha(
  siteKey: 'crvl_site_xxx',
  width: 320,
  height: 80,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.grey.shade300),
  ),
  onVerify: (token) => _handleToken(token),
)
```

### In a Form

```dart
class _ContactFormState extends State<ContactForm> {
  String? _captchaToken;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(decoration: InputDecoration(labelText: 'Email')),
        TextField(decoration: InputDecoration(labelText: 'Message')),
        const SizedBox(height: 16),
        CrovlyCaptcha(
          siteKey: 'crvl_site_xxx',
          theme: CrovlyTheme.auto,
          onVerify: (token) {
            setState(() => _captchaToken = token);
          },
          onExpire: () {
            setState(() => _captchaToken = null);
          },
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _captchaToken != null ? _submit : null,
          child: const Text('Submit'),
        ),
      ],
    );
  }

  void _submit() {
    // Send _captchaToken to your backend
  }
}
```

### Custom API URL

For self-hosted Crovly instances:

```dart
CrovlyCaptcha(
  siteKey: 'crvl_site_xxx',
  apiUrl: 'https://captcha.yourdomain.com',
  onVerify: (token) => _handleToken(token),
)
```

## Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `siteKey` | `String` | *required* | Your site key from the Crovly dashboard |
| `theme` | `CrovlyTheme` | `auto` | Color theme: `light`, `dark`, or `auto` |
| `size` | `CrovlySize` | `normal` | Widget mode: `normal` or `invisible` |
| `lang` | `String?` | `null` | Language code (e.g. `"en"`, `"tr"`) |
| `onVerify` | `Function(String)?` | `null` | Called with token on successful verification |
| `onError` | `Function(String, String)?` | `null` | Called with error code and message |
| `onExpire` | `VoidCallback?` | `null` | Called when the token expires |
| `apiUrl` | `String` | `https://get.crovly.com` | Base URL for widget script |
| `width` | `double` | `double.infinity` | Widget width |
| `height` | `double` | `65` | Widget height |
| `decoration` | `BoxDecoration?` | `null` | Container decoration |

## Backend Verification

After obtaining the token from `onVerify`, verify it on your backend:

```dart
// Example using http package
final response = await http.post(
  Uri.parse('https://api.crovly.com/verify-token'),
  headers: {
    'Authorization': 'Bearer crvl_secret_xxx',
    'Content-Type': 'application/json',
  },
  body: jsonEncode({
    'token': captchaToken,
    'expectedIp': clientIp,
  }),
);

final result = jsonDecode(response.body);
if (result['success'] == true) {
  // Token is valid
}
```

## Error Codes

| Code | Description |
|------|-------------|
| `TIMEOUT` | Challenge took too long to solve |
| `NETWORK_ERROR` | Failed to reach the Crovly API |
| `CHALLENGE_FAILED` | PoW challenge could not be solved |
| `VERIFICATION_FAILED` | Server rejected the verification |
| `UNKNOWN` | Unexpected error |

## Requirements

- Flutter 3.10+
- Dart 3.0+
- Android: minSdkVersion 20
- iOS: 14.0+

## Documentation

Full documentation at [docs.crovly.com](https://docs.crovly.com).

## License

MIT
