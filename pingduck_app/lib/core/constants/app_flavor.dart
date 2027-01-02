import 'package:flutter/services.dart';

import 'supabase_config.dart';

/// Application flavors for PingDuck.
enum AppFlavor {
  dev,
  prod;

  /// Returns the current active runtime flavor based on `APP_ENV` or Flutter's [appFlavor].
  static AppFlavor get current {
    if (appEnv == 'dev' || appFlavor == 'dev') {
      return AppFlavor.dev;
    }
    return AppFlavor.prod;
  }

  /// True when running in the development flavor.
  bool get isDev => this == AppFlavor.dev;

  /// True when running in the production flavor.
  bool get isProd => this == AppFlavor.prod;

  /// Human-readable name for logging or display.
  String get label => this == AppFlavor.dev ? 'dev' : 'prod';
}
