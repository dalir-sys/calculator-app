// Pure-Dart unit conversion model (no Flutter imports so it is trivially
// unit-testable). Each category converts through a common base unit using a
// linear factor, except temperature which needs affine formulas.

class UnitDef {
  const UnitDef(this.id, this.name, this.symbol, this.factor);
  final String id;
  final String name;
  final String symbol;

  /// Multiplier to convert a value in this unit into the category's base unit.
  final double factor;
}

class UnitCategory {
  const UnitCategory(this.id, this.name, this.units, {this.isTemperature = false});
  final String id;
  final String name;
  final List<UnitDef> units;
  final bool isTemperature;

  UnitDef byId(String id) => units.firstWhere((u) => u.id == id);
}

/// Converts [value] from [fromId] to [toId] within [category].
double convertUnit(UnitCategory category, double value, String fromId, String toId) {
  if (category.isTemperature) {
    final celsius = _toCelsius(value, fromId);
    return _fromCelsius(celsius, toId);
  }
  final from = category.byId(fromId);
  final to = category.byId(toId);
  return value * from.factor / to.factor;
}

double _toCelsius(double v, String unit) {
  switch (unit) {
    case 'c':
      return v;
    case 'f':
      return (v - 32) * 5 / 9;
    case 'k':
      return v - 273.15;
    case 'r': // Rankine
      return (v - 491.67) * 5 / 9;
  }
  throw ArgumentError('Unknown temperature unit $unit');
}

double _fromCelsius(double c, String unit) {
  switch (unit) {
    case 'c':
      return c;
    case 'f':
      return c * 9 / 5 + 32;
    case 'k':
      return c + 273.15;
    case 'r':
      return (c + 273.15) * 9 / 5;
  }
  throw ArgumentError('Unknown temperature unit $unit');
}

const List<UnitCategory> kUnitCategories = [
  UnitCategory('length', 'Length', [
    UnitDef('m', 'Meter', 'm', 1),
    UnitDef('km', 'Kilometer', 'km', 1000),
    UnitDef('cm', 'Centimeter', 'cm', 0.01),
    UnitDef('mm', 'Millimeter', 'mm', 0.001),
    UnitDef('um', 'Micrometer', 'µm', 1e-6),
    UnitDef('mi', 'Mile', 'mi', 1609.344),
    UnitDef('yd', 'Yard', 'yd', 0.9144),
    UnitDef('ft', 'Foot', 'ft', 0.3048),
    UnitDef('in', 'Inch', 'in', 0.0254),
    UnitDef('nmi', 'Nautical mile', 'nmi', 1852),
  ]),
  UnitCategory('weight', 'Weight', [
    UnitDef('kg', 'Kilogram', 'kg', 1),
    UnitDef('g', 'Gram', 'g', 0.001),
    UnitDef('mg', 'Milligram', 'mg', 1e-6),
    UnitDef('t', 'Tonne', 't', 1000),
    UnitDef('lb', 'Pound', 'lb', 0.45359237),
    UnitDef('oz', 'Ounce', 'oz', 0.028349523125),
    UnitDef('st', 'Stone', 'st', 6.35029318),
  ]),
  UnitCategory('temperature', 'Temperature', [
    UnitDef('c', 'Celsius', '°C', 1),
    UnitDef('f', 'Fahrenheit', '°F', 1),
    UnitDef('k', 'Kelvin', 'K', 1),
    UnitDef('r', 'Rankine', '°R', 1),
  ], isTemperature: true),
  UnitCategory('area', 'Area', [
    UnitDef('m2', 'Square meter', 'm²', 1),
    UnitDef('km2', 'Square kilometer', 'km²', 1e6),
    UnitDef('cm2', 'Square centimeter', 'cm²', 1e-4),
    UnitDef('ha', 'Hectare', 'ha', 1e4),
    UnitDef('acre', 'Acre', 'acre', 4046.8564224),
    UnitDef('ft2', 'Square foot', 'ft²', 0.09290304),
    UnitDef('in2', 'Square inch', 'in²', 0.00064516),
    UnitDef('mi2', 'Square mile', 'mi²', 2589988.110336),
  ]),
  UnitCategory('volume', 'Volume', [
    UnitDef('l', 'Liter', 'L', 1),
    UnitDef('ml', 'Milliliter', 'mL', 0.001),
    UnitDef('m3', 'Cubic meter', 'm³', 1000),
    UnitDef('gal', 'Gallon (US)', 'gal', 3.785411784),
    UnitDef('qt', 'Quart (US)', 'qt', 0.946352946),
    UnitDef('pt', 'Pint (US)', 'pt', 0.473176473),
    UnitDef('cup', 'Cup (US)', 'cup', 0.2365882365),
    UnitDef('floz', 'Fluid ounce (US)', 'fl oz', 0.0295735295625),
    UnitDef('tbsp', 'Tablespoon', 'tbsp', 0.0147867648),
    UnitDef('tsp', 'Teaspoon', 'tsp', 0.00492892159),
  ]),
  UnitCategory('speed', 'Speed', [
    UnitDef('mps', 'Meter/second', 'm/s', 1),
    UnitDef('kmh', 'Kilometer/hour', 'km/h', 0.2777777778),
    UnitDef('mph', 'Mile/hour', 'mph', 0.44704),
    UnitDef('knot', 'Knot', 'kn', 0.5144444444),
    UnitDef('fps', 'Foot/second', 'ft/s', 0.3048),
  ]),
  UnitCategory('time', 'Time', [
    UnitDef('s', 'Second', 's', 1),
    UnitDef('ms', 'Millisecond', 'ms', 0.001),
    UnitDef('min', 'Minute', 'min', 60),
    UnitDef('h', 'Hour', 'h', 3600),
    UnitDef('day', 'Day', 'day', 86400),
    UnitDef('week', 'Week', 'week', 604800),
    UnitDef('month', 'Month (avg)', 'mo', 2629800),
    UnitDef('year', 'Year', 'yr', 31557600),
  ]),
  UnitCategory('energy', 'Energy', [
    UnitDef('j', 'Joule', 'J', 1),
    UnitDef('kj', 'Kilojoule', 'kJ', 1000),
    UnitDef('cal', 'Calorie', 'cal', 4.184),
    UnitDef('kcal', 'Kilocalorie', 'kcal', 4184),
    UnitDef('wh', 'Watt-hour', 'Wh', 3600),
    UnitDef('kwh', 'Kilowatt-hour', 'kWh', 3.6e6),
    UnitDef('btu', 'BTU', 'BTU', 1055.05585262),
    UnitDef('ftlb', 'Foot-pound', 'ft·lb', 1.3558179483),
  ]),
  UnitCategory('pressure', 'Pressure', [
    UnitDef('pa', 'Pascal', 'Pa', 1),
    UnitDef('kpa', 'Kilopascal', 'kPa', 1000),
    UnitDef('bar', 'Bar', 'bar', 1e5),
    UnitDef('atm', 'Atmosphere', 'atm', 101325),
    UnitDef('mmhg', 'mmHg', 'mmHg', 133.322387415),
    UnitDef('psi', 'PSI', 'psi', 6894.757293168),
  ]),
  UnitCategory('data', 'Data', [
    UnitDef('b', 'Byte', 'B', 1),
    UnitDef('bit', 'Bit', 'bit', 0.125),
    UnitDef('kb', 'Kilobyte', 'KB', 1000),
    UnitDef('mb', 'Megabyte', 'MB', 1e6),
    UnitDef('gb', 'Gigabyte', 'GB', 1e9),
    UnitDef('tb', 'Terabyte', 'TB', 1e12),
    UnitDef('kib', 'Kibibyte', 'KiB', 1024),
    UnitDef('mib', 'Mebibyte', 'MiB', 1048576),
    UnitDef('gib', 'Gibibyte', 'GiB', 1073741824),
  ]),
];
