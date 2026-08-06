// Pure health-calculation helpers (BMI, BMR, calorie needs, ideal weight).

enum Sex { male, female }

enum Activity { sedentary, light, moderate, active, veryActive }

extension ActivityFactor on Activity {
  double get factor {
    switch (this) {
      case Activity.sedentary:
        return 1.2;
      case Activity.light:
        return 1.375;
      case Activity.moderate:
        return 1.55;
      case Activity.active:
        return 1.725;
      case Activity.veryActive:
        return 1.9;
    }
  }

  String get label {
    switch (this) {
      case Activity.sedentary:
        return 'Sedentary';
      case Activity.light:
        return 'Light';
      case Activity.moderate:
        return 'Moderate';
      case Activity.active:
        return 'Active';
      case Activity.veryActive:
        return 'Very active';
    }
  }
}

/// Body Mass Index = kg / m².
double bmi({required double weightKg, required double heightCm}) {
  if (heightCm <= 0) throw ArgumentError('height must be positive');
  final m = heightCm / 100;
  return weightKg / (m * m);
}

String bmiCategory(double bmiValue) {
  if (bmiValue < 18.5) return 'Underweight';
  if (bmiValue < 25) return 'Normal';
  if (bmiValue < 30) return 'Overweight';
  return 'Obese';
}

/// Basal Metabolic Rate using the Mifflin-St Jeor equation (kcal/day).
double bmr({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int ageYears,
}) {
  final base = 10 * weightKg + 6.25 * heightCm - 5 * ageYears;
  return sex == Sex.male ? base + 5 : base - 161;
}

/// Total daily energy expenditure (kcal/day).
double dailyCalories({
  required Sex sex,
  required double weightKg,
  required double heightCm,
  required int ageYears,
  required Activity activity,
}) {
  return bmr(sex: sex, weightKg: weightKg, heightCm: heightCm, ageYears: ageYears) *
      activity.factor;
}

/// Ideal body weight (kg) using the Devine formula.
double idealWeight({required Sex sex, required double heightCm}) {
  final inchesOver5ft = (heightCm - 152.4) / 2.54;
  final base = sex == Sex.male ? 50.0 : 45.5;
  return base + 2.3 * inchesOver5ft;
}
