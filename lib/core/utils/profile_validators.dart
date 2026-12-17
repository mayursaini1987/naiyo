import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Shared validation, normalization, and avatar image resolution for profile fields.
abstract final class ProfileValidators {
  static const List<String> genderOptions = ['Male', 'Female'];

  /// Validates mandatory full name input.
  static String? validateFullName(String? raw) {
    if ((raw?.trim() ?? '').isEmpty) {
      return 'Please enter your full name.';
    }
    return null;
  }

  /// Validates mandatory city/area input.
  static String? validateCityOrArea(String? raw) {
    if ((raw?.trim() ?? '').isEmpty) {
      return 'Please enter your city or area.';
    }
    return null;
  }

  /// Returns true when all mandatory User Details inputs are present and valid.
  static bool hasAllMandatoryUserDetails({
    required String? name,
    required String? gender,
    required Object? age,
    required String? city,
  }) {
    return validateFullName(name) == null &&
        validateGender(gender) == null &&
        parseValidAge(age) != null &&
        validateCityOrArea(city) == null;
  }

  /// Normalizes incoming gender strings to `'Male'` or `'Female'`, or null if invalid.
  static String? normalizeGender(String? raw) {
    final lower = raw?.trim().toLowerCase();
    return switch (lower) {
      'male' => 'Male',
      'female' => 'Female',
      _ => null,
    };
  }

  /// Validates mandatory `'How do you identify yourself'` selection.
  static String? validateGender(String? raw) {
    if (normalizeGender(raw) == null) {
      return 'Please select how you identify yourself (Male or Female).';
    }
    return null;
  }

  /// Parses an age string or number, returning `null` if invalid or out of range.
  static int? parseValidAge(Object? raw) {
    final int? parsed;
    if (raw is int) {
      parsed = raw;
    } else if (raw is num) {
      parsed = raw.toInt();
    } else if (raw is String) {
      parsed = int.tryParse(raw.trim());
    } else {
      parsed = null;
    }
    if (parsed == null || parsed < 1 || parsed > 120) {
      return null;
    }
    return parsed;
  }

  /// Validates mandatory age input.
  static String? validateAgeText(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your age.';
    }
    if (parseValidAge(trimmed) == null) {
      return 'Please enter a valid age between 1 and 120.';
    }
    return null;
  }

  /// Resolves a preview [ImageProvider] from picked bytes, a data URI, or an HTTP(S) URL.
  static ImageProvider? resolveProfileImage({
    Uint8List? memoryBytes,
    String? photoUrl,
  }) {
    if (memoryBytes != null && memoryBytes.isNotEmpty) {
      return MemoryImage(memoryBytes);
    }
    final source = photoUrl?.trim();
    if (source == null || source.isEmpty) return null;

    if (source.startsWith('data:image/')) {
      final commaIndex = source.indexOf(',');
      if (commaIndex > 0 && commaIndex + 1 < source.length) {
        try {
          final bytes = base64Decode(source.substring(commaIndex + 1));
          if (bytes.isNotEmpty) {
            return MemoryImage(bytes);
          }
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return NetworkImage(source);
    }
    return null;
  }
}
