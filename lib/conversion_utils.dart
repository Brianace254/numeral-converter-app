// This file contains the logic for converting numbers with fractional parts.

/// Converts a string representation of a number from a given base to a double.
/// Example: "1A.8" from base 16 -> 26.5
double stringToDouble(String value, int base) {
  if (value.isEmpty) return 0.0;

  List<String> parts = value.split('.');
  String integerPartString = parts[0];
  String fractionalPartString = parts.length > 1 ? parts[1] : "";

  // Convert the integer part
  int integerValue = int.tryParse(integerPartString, radix: base) ?? 0;

  // Convert the fractional part
  double fractionalValue = 0.0;
  if (fractionalPartString.isNotEmpty) {
    for (int i = 0; i < fractionalPartString.length; i++) {
      int digit = int.tryParse(fractionalPartString[i], radix: base) ?? 0;
      fractionalValue += digit / _power(base, i + 1);
    }
  }

  return integerValue + fractionalValue;
}

/// Converts a double to its string representation in a given base.
/// Example: 26.5 to base 16 -> "1A.8"
String doubleToString(double value, int base, {int precision = 8}) {
  if (value == 0.0) return "0";

  // Get the integer and fractional parts
  int integerPart = value.truncate();
  double fractionalPart = value - integerPart;

  // Convert the integer part
  String integerString = integerPart.toRadixString(base).toUpperCase();

  // Convert the fractional part
  if (fractionalPart == 0.0) {
    return integerString;
  }

  String fractionalString = "";
  for (int i = 0; i < precision; i++) {
    fractionalPart *= base;
    int digit = fractionalPart.truncate();
    fractionalString += digit.toRadixString(base).toUpperCase();
    fractionalPart -= digit;

    if (fractionalPart == 0.0) break;
  }

  return "$integerString.$fractionalString";
}

// Helper function for calculating power, as `math.pow` can be complex.
double _power(int base, int exponent) {
  double result = 1.0;
  for (int i = 0; i < exponent; i++) {
    result *= base;
  }
  return result;
}