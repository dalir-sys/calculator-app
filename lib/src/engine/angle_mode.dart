/// The unit used to interpret arguments to trigonometric functions.
enum AngleMode { radians, degrees, gradians }

extension AngleModeLabel on AngleMode {
  String get label {
    switch (this) {
      case AngleMode.radians:
        return 'RAD';
      case AngleMode.degrees:
        return 'DEG';
      case AngleMode.gradians:
        return 'GRAD';
    }
  }

  /// Converts an angle expressed in this mode into radians.
  double toRadians(double value) {
    switch (this) {
      case AngleMode.radians:
        return value;
      case AngleMode.degrees:
        return value * 3.141592653589793 / 180.0;
      case AngleMode.gradians:
        return value * 3.141592653589793 / 200.0;
    }
  }

  /// Converts an angle expressed in radians into this mode.
  double fromRadians(double value) {
    switch (this) {
      case AngleMode.radians:
        return value;
      case AngleMode.degrees:
        return value * 180.0 / 3.141592653589793;
      case AngleMode.gradians:
        return value * 200.0 / 3.141592653589793;
    }
  }
}
