import 'package:flutter/foundation.dart';

/// Which optional features work on the platform the app is running on.
///
/// Some plugins have no Windows or Linux implementation and throw a
/// MissingPluginException there, so callers must check before using them.
class PlatformSupport {
  PlatformSupport._();

  static bool get isDesktopOs =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static bool get _isWindowsOrLinux =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  /// firebase_messaging: Android, iOS, macOS and web only.
  static bool get pushNotifications => !_isWindowsOrLinux;

  /// google_sign_in: Android, iOS, macOS and web only.
  static bool get googleSignIn => !_isWindowsOrLinux;
}
