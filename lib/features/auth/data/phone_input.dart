// Input normalisation for the login form.

/// Latin digits for Persian (U+06F0..) and Arabic-Indic (U+0660..) digits.
String toLatinDigits(String input) {
  final b = StringBuffer();
  for (final u in input.runes) {
    if (u >= 0x06F0 && u <= 0x06F9) {
      b.writeCharCode(0x30 + u - 0x06F0);
    } else if (u >= 0x0660 && u <= 0x0669) {
      b.writeCharCode(0x30 + u - 0x0660);
    } else {
      b.writeCharCode(u);
    }
  }
  return b.toString();
}

/// Normalises an Iranian mobile number to the contract's `Phone` pattern
/// (`^09\d{9}$`). Accepts Persian/Arabic digits, spaces/dashes and the
/// `09…`, `9…`, `+989…`, `989…`, `00989…` forms. Returns null if invalid.
String? normalizePhone(String input) {
  var s = toLatinDigits(input).replaceAll(RegExp(r'[\s\-()‌‎‏]'), '');
  if (s.startsWith('+')) s = s.substring(1);
  if (s.startsWith('0098')) {
    s = '0${s.substring(4)}';
  } else if (s.startsWith('98') && s.length == 12) {
    s = '0${s.substring(2)}';
  } else if (s.startsWith('9') && s.length == 10) {
    s = '0$s';
  }
  return RegExp(r'^09\d{9}$').hasMatch(s) ? s : null;
}

/// Trims and lower-cases an email address; null unless it looks like `x@y.z`
/// and fits the contract's 254 characters.
String? normalizeEmail(String input) {
  final s = input.trim().toLowerCase();
  if (s.length > 254) return null;
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s) ? s : null;
}

/// Normalises an OTP code to the contract's `^\d{4,8}$`; null if invalid.
String? normalizeCode(String input) {
  final s = toLatinDigits(input).replaceAll(RegExp(r'\s'), '');
  return RegExp(r'^\d{4,8}$').hasMatch(s) ? s : null;
}
