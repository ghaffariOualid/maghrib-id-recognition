import 'dart:ui';

// Moroccan ID Card Field Detection Functions

/// Detects "Nom" (Last Name) field labels in French with improved OCR error handling
bool checkNomField(String dataText) {
  final text = dataText.toLowerCase().trim();

  // Exact matches
  if (text == "nom" || text == "nom:" || text == "nom." || text == "norn") {
    return true;
  }

  // Handle OCR errors and variations
  final nomVariations = [
    "norn", "nom", "noom", "noin", "noni", "norn:", "nom:", "noom:", "noin:",
    "n0m", "n0m:", "n0rn", "n0rn:", // OCR may confuse 'o' with '0'
    "nqm", "nqm:", "nqrn", "nqrn:", // OCR may confuse 'o' with 'q'
    "narn", "narn:", "narn.", // OCR may confuse 'o' with 'a'
  ];

  for (String variation in nomVariations) {
    if (text == variation || text.startsWith(variation)) {
      return true;
    }
  }

  // Check if text contains nom but isn't a name itself
  if (text.contains("nom") && text.length <= 6) {
    return true;
  }

  return false;
}

/// Detects "Prénom" (First Name) field labels in French with improved OCR error handling
bool checkPrenomField(String dataText) {
  final text = dataText.toLowerCase().trim();

  // Exact matches
  if (text == "prénom" || text == "prenom" || text == "prénom:" || text == "prenom:") {
    return true;
  }

  // Handle OCR errors and variations
  final prenomVariations = [
    "prenom", "prénom", "prenorn", "prénorn", "prenon", "prénon",
    "prenom:", "prénom:", "prenorn:", "prénorn:", "prenon:", "prénon:",
    "prenom.", "prénom.", "prenorn.", "prénorn.", "prenon.", "prénon.",
    "prenorr", "prénorr", "prenorr:", "prénorr:", // OCR may confuse 'm' with 'rr'
    "prenam", "prénam", "prenam:", "prénam:", // OCR may confuse 'o' with 'a'
    "prenurn", "prénurn", "prenurn:", "prénurn:", // OCR may confuse 'o' with 'u'
    "pr6nom", "pr6nom:", "pr6norn", "pr6norn:", // OCR may confuse 'é' with '6'
    "prénqm", "prénqm:", "prenqm", "prenqm:", // OCR may confuse 'o' with 'q'
  ];

  for (String variation in prenomVariations) {
    if (text == variation || text.startsWith(variation)) {
      return true;
    }
  }

  // Check if text contains prenom variations but isn't a name itself
  if ((text.contains("prenom") || text.contains("prénom")) && text.length <= 10) {
    return true;
  }

  return false;
}

/// Detects "Date de naissance" (Date of Birth) field labels in French with improved OCR error handling
bool checkDateNaissanceField(String dataText) {
  final text = dataText.toLowerCase().trim();

  // Exact matches
  if (text == "né" || text == "ne" || text == "né:" || text == "ne:" ||
      text == "naissance" || text == "naiss" || text == "date" || text == "date:") {
    return true;
  }

  // Handle OCR errors and variations for birth date
  final dateVariations = [
    "né", "ne", "né:", "ne:", "né.", "ne.",
    "naissance", "naiss", "naiss:", "naiss.",
    "date", "date:", "date.", "date de",
    "né le", "ne le", "né le:", "ne le:",
    "n6", "n6:", "n6.", // OCR may confuse 'é' with '6'
    "n3", "n3:", "n3.", // OCR may confuse 'é' with '3'
    "nê", "nê:", "nê.", // OCR may confuse 'é' with 'ê'
    "nè", "nè:", "nè.", // OCR may confuse 'é' with 'è'
    "nai", "nai:", "nai.", // Partial "naissance"
    "naiss", "naiss:", "naiss.", // Partial "naissance"
    "naissance:", "naissance.", // Full "naissance"
    "d'ate", "d'ate:", // OCR error for "date"
    "oate", "oate:", // OCR error for "date"
    "0ate", "0ate:", // OCR error for "date"
  ];

  for (String variation in dateVariations) {
    if (text == variation || text.startsWith(variation)) {
      return true;
    }
  }

  // Check for partial matches
  if ((text.contains("naissance") || text.contains("naiss") ||
       text.contains("né le") || text.contains("ne le")) && text.length <= 15) {
    return true;
  }

  return false;
}

/// Detects CIN (National ID Number) field labels
bool checkCinField(String dataText) {
  final text = dataText.toLowerCase().trim();
  return text == "cin" ||
         text == "cin:" ||
         text == "c.i.n" ||
         text == "c.i.n:" ||
         text == "n°" ||
         text == "no" ||
         text == "numero" ||
         text == "numéro" ||
         text.contains("cin");
}

/// Validates Moroccan CIN format (letter followed by numbers, e.g., K12345678)
bool isValidMoroccanCin(String text) {
  final cleanText = text.trim().toUpperCase();
  // Moroccan CIN format: 1 letter followed by 8 digits
  final cinRegex = RegExp(r'^[A-Z]\d{8}$');
  return cinRegex.hasMatch(cleanText);
}

/// Detects if text contains a potential Moroccan CIN number
bool containsMoroccanCin(String dataText) {
  final text = dataText.trim().toUpperCase();
  // Look for pattern: letter followed by digits
  final cinPattern = RegExp(r'[A-Z]\d{6,9}');
  return cinPattern.hasMatch(text);
}

/// Validates French date format (DD.MM.YYYY or DD/MM/YYYY) with strict constraints
bool isValidFrenchDate(String text) {
  final cleanText = text.trim();

  // French date formats: DD.MM.YYYY or DD/MM/YYYY
  final dateRegex = RegExp(r'^\d{1,2}[./]\d{1,2}[./]\d{4}$');
  if (!dateRegex.hasMatch(cleanText)) {
    return false;
  }

  // Parse and validate date components
  return _validateDateComponents(cleanText);
}

/// Validates date components for logical consistency
bool _validateDateComponents(String dateText) {
  try {
    // Extract components
    final parts = dateText.split(RegExp(r'[./]'));
    if (parts.length != 3) return false;

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) return false;

    // Validate ranges
    if (day < 1 || day > 31) return false;
    if (month < 1 || month > 12) return false;
    if (year < 1900 || year > DateTime.now().year) return false;

    // Validate days per month
    final daysInMonth = _getDaysInMonth(month, year);
    if (day > daysInMonth) return false;

    // Additional validation for birth dates (should be reasonable)
    final birthDate = DateTime(year, month, day);
    final now = DateTime.now();
    final age = now.difference(birthDate).inDays ~/ 365;

    // Age should be between 0 and 120 years
    if (age < 0 || age > 120) return false;

    return true;
  } catch (e) {
    return false;
  }
}

/// Gets the number of days in a given month/year (handles leap years)
int _getDaysInMonth(int month, int year) {
  switch (month) {
    case 1: case 3: case 5: case 7: case 8: case 10: case 12:
      return 31;
    case 4: case 6: case 9: case 11:
      return 30;
    case 2:
      return _isLeapYear(year) ? 29 : 28;
    default:
      return 0;
  }
}

/// Checks if a year is a leap year
bool _isLeapYear(int year) {
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
}

/// Detects if text contains a potential French date
bool containsFrenchDate(String dataText) {
  final text = dataText.trim();
  // Look for date patterns
  final datePattern = RegExp(r'\d{1,2}[./]\d{1,2}[./]\d{4}');
  return datePattern.hasMatch(text);
}

/// Normalizes Moroccan name text (removes common OCR errors)
String normalizeMoroccanName(String text) {
  String result = text.trim();

  // Remove field labels and common OCR artifacts
  result = result
      .replaceAll(RegExp(r'nom:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'prénom:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'prenom:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'prenorn:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'prénorn:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'norn:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'noom:?\.?', caseSensitive: false), '')
      .replaceAll(RegExp(r'noin:?\.?', caseSensitive: false), '')
      .trim();

  // Remove leading/trailing punctuation
  result = result.replaceAll(RegExp(r'^[:\.\-\s]+|[:\.\-\s]+$'), '');

  // Skip if result is too short to be a name or contains only numbers
  if (result.length < 2 || RegExp(r'^\d+$').hasMatch(result)) {
    return '';
  }

  // Capitalize first letter of each word
  return result.split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}

/// Validates if text looks like a Moroccan name (not a field label or other data)
bool isValidMoroccanName(String text) {
  final cleanText = text.trim();

  print("🔍 Validation du nom: '$cleanText'");

  // VERSION TEMPORAIRE TRÈS PERMISSIVE POUR DIAGNOSTIC

  // Must be at least 2 characters
  if (cleanText.length < 2) {
    print("   ❌ Trop court (< 2 caractères)");
    return false;
  }

  // Should not be a date or CIN
  if (containsFrenchDate(cleanText)) {
    print("   ❌ Détecté comme date");
    return false;
  }

  if (containsMoroccanCin(cleanText)) {
    print("   ❌ Détecté comme CIN");
    return false;
  }

  // Should not be mostly numbers
  final digitCount = RegExp(r'\d').allMatches(cleanText).length;
  if (digitCount > cleanText.length * 0.8) { // Très permissif : 80% de chiffres
    print("   ❌ Trop de chiffres ($digitCount/${cleanText.length})");
    return false;
  }

  // Should contain some letters (très permissif)
  final letterCount = RegExp(r'[a-zA-ZÀ-ÿ]').allMatches(cleanText).length;
  if (letterCount < 2) { // Au moins 2 lettres
    print("   ❌ Pas assez de lettres ($letterCount/${cleanText.length})");
    return false;
  }

  // TEMPORAIREMENT DÉSACTIVÉ POUR DIAGNOSTIC
  // Exclure SEULEMENT les mots les plus évidents
  final obviousExclusions = ['ROYAUME', 'MAROC', 'CARTE'];

  final upperText = cleanText.toUpperCase();

  // Vérifier seulement les exclusions évidentes
  for (String excluded in obviousExclusions) {
    if (upperText == excluded) {
      print("   ❌ Mot évident exclu: '$excluded'");
      return false;
    }
  }

  // VERSION TRÈS PERMISSIVE POUR DIAGNOSTIC
  print("   ✅ Nom accepté (mode diagnostic): '$cleanText'");
  return true;
}

/// Normalizes Moroccan CIN text
String normalizeMoroccanCin(String text) {
  String result = text.trim().toUpperCase();
  
  // Remove field labels and common OCR artifacts
  result = result
      .replaceAll(RegExp(r'cin:?', caseSensitive: false), '')
      .replaceAll(RegExp(r'c\.i\.n:?', caseSensitive: false), '')
      .replaceAll(RegExp(r'n°:?', caseSensitive: false), '')
      .replaceAll(RegExp(r'no:?', caseSensitive: false), '')
      .replaceAll(RegExp(r'numero:?', caseSensitive: false), '')
      .replaceAll(RegExp(r'numéro:?', caseSensitive: false), '')
      .replaceAll(' ', '')
      .replaceAll('-', '')
      .trim();
  
  return result;
}

/// Normalizes French date text with enhanced validation
String normalizeFrenchDate(String text) {
  String result = text.trim();

  // Remove field labels and common prefixes
  result = result
      .replaceAll(RegExp(r'né:?\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'ne:?\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'date:?\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'naissance:?\s*', caseSensitive: false), '')
      .replaceAll(RegExp(r'le\s+', caseSensitive: false), '')
      .replaceAll(RegExp(r'à\s+', caseSensitive: false), '')
      .replaceAll(RegExp(r'en\s+', caseSensitive: false), '')
      .trim();

  // Extract only the date pattern
  final datePattern = RegExp(r'\d{1,2}[./]\d{1,2}[./]\d{4}');
  final match = datePattern.firstMatch(result);

  if (match != null) {
    String dateStr = match.group(0)!;

    // Normalize separators to dots
    dateStr = dateStr.replaceAll('/', '.');

    // Ensure DD.MM.YYYY format (pad with zeros if needed)
    final parts = dateStr.split('.');
    if (parts.length == 3) {
      final day = parts[0].padLeft(2, '0');
      final month = parts[1].padLeft(2, '0');
      final year = parts[2];

      final normalizedDate = '$day.$month.$year';

      // Final validation
      if (isValidFrenchDate(normalizedDate)) {
        return normalizedDate;
      }
    }
  }

  return '';
}

/// Enhanced bounding box detection for Moroccan ID layout
bool isInsideMoroccanField(Rect? rect, Rect? fieldRect) {
  if (rect == null || fieldRect == null) {
    return false;
  }

  // More flexible bounding box detection for Moroccan ID layout
  return rect.center.dy >= fieldRect.top - 15 &&
         rect.center.dy <= fieldRect.bottom + 15 &&
         rect.center.dx >= fieldRect.left - 30 &&
         rect.center.dx <= fieldRect.right + 150; // Extended right margin for values
}

/// Detects if text is in the expected position relative to a field label for Moroccan IDs
bool isInExpectedPosition(Rect? textRect, Rect? labelRect, {bool isRightOf = true}) {
  if (textRect == null || labelRect == null) {
    return false;
  }

  if (isRightOf) {
    // Text should be to the right of the label (most common in Moroccan IDs)
    // Allow for more vertical tolerance and horizontal spacing
    return textRect.center.dy >= labelRect.top - 20 &&
           textRect.center.dy <= labelRect.bottom + 20 &&
           textRect.left >= labelRect.right - 15 &&
           textRect.left <= labelRect.right + 200; // Allow wider spacing
  } else {
    // Text should be below the label (alternative layout)
    return textRect.top >= labelRect.bottom - 15 &&
           textRect.top <= labelRect.bottom + 30 &&
           textRect.center.dx >= labelRect.left - 30 &&
           textRect.center.dx <= labelRect.right + 30;
  }
}

/// Improved position detection that checks multiple layout possibilities
bool isInMoroccanFieldPosition(Rect? textRect, Rect? labelRect) {
  if (textRect == null || labelRect == null) {
    return false;
  }

  // Check if text is to the right of label (primary layout)
  bool isRightOfLabel = textRect.center.dy >= labelRect.top - 25 &&
                       textRect.center.dy <= labelRect.bottom + 25 &&
                       textRect.left >= labelRect.right - 20 &&
                       textRect.left <= labelRect.right + 250;

  // Check if text is below label (secondary layout)
  bool isBelowLabel = textRect.top >= labelRect.bottom - 20 &&
                     textRect.top <= labelRect.bottom + 40 &&
                     textRect.center.dx >= labelRect.left - 40 &&
                     textRect.center.dx <= labelRect.right + 40;

  // Check if text is on the same line as label (inline layout)
  bool isSameLine = (textRect.center.dy - labelRect.center.dy).abs() <= 15 &&
                   textRect.left >= labelRect.right - 10 &&
                   textRect.left <= labelRect.right + 300;

  return isRightOfLabel || isBelowLabel || isSameLine;
}
