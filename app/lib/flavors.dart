enum Flavor {
  dev,
  stage,
  prod,
}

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

}
