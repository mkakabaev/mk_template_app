enum Flavor { dev, stage, prod }

class F {
  static late final Flavor appFlavor;

  static String get name => appFlavor.name;

  static String get title {
    switch (appFlavor) {
      case Flavor.dev:
        return 'MK Template App Dev';
      case Flavor.stage:
        return 'MK Template App Stage';
      case Flavor.prod:
        return 'MK Template App';
    }
  }

  /// Local FastAPI in `backend/`. iOS Simulator / desktop: 127.0.0.1.
  /// Android emulator: http://10.0.2.2:8000. Physical device: machine LAN IP.
  static String get apiBaseUrl {
    switch (appFlavor) {
      case Flavor.dev:
      case Flavor.stage:
      case Flavor.prod:
        return 'http://127.0.0.1:8000';
    }
  }
}
