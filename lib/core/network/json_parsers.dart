/// Safe JSON coercion helpers for mixed PHP/MySQL and JSON types.
String parseJsonString(Object? value, [String fallback = '']) {
  if (value == null) return fallback;
  final text = value.toString();
  return text.isEmpty ? fallback : text;
}

String? parseJsonNullableString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String? parseJsonFirstNonEmptyString(Iterable<Object?> values) {
  for (final value in values) {
    final text = parseJsonNullableString(value);
    if (text != null) return text;
  }
  return null;
}

bool parseJsonBool(Object? value, [bool fallback = false]) {
  return switch (value) {
    bool b => b,
    num n => n != 0,
    String s => s == '1' || s.toLowerCase() == 'true',
    _ => fallback,
  };
}

int parseJsonInt(Object? value, [int fallback = 0]) {
  return switch (value) {
    int i => i,
    num n => n.toInt(),
    String s => int.tryParse(s) ?? double.tryParse(s)?.toInt() ?? fallback,
    _ => fallback,
  };
}

double parseJsonDouble(Object? value, [double fallback = 0.0]) {
  return switch (value) {
    double d => d,
    num n => n.toDouble(),
    String s => double.tryParse(s) ?? fallback,
    _ => fallback,
  };
}
