/// Страны для маски телефона на экране входа (5 стран запуска).
enum PhoneCountry {
  ru,
  kz,
  uz,
  ge,
  tj,
}

extension PhoneCountryX on PhoneCountry {
  String get flag => switch (this) {
        PhoneCountry.ru => '🇷🇺',
        PhoneCountry.kz => '🇰🇿',
        PhoneCountry.uz => '🇺🇿',
        PhoneCountry.ge => '🇬🇪',
        PhoneCountry.tj => '🇹🇯',
      };

  String get label => switch (this) {
        PhoneCountry.ru => 'Россия',
        PhoneCountry.kz => 'Казахстан',
        PhoneCountry.uz => 'Узбекистан',
        PhoneCountry.ge => 'Грузия',
        PhoneCountry.tj => 'Таджикистан',
      };

  /// Маска для [MaskedInputFormatter] (`0` = цифра).
  String get mask => maskForNational('');

  String get dialDigits => switch (this) {
        PhoneCountry.ru => '7',
        PhoneCountry.kz => '7',
        PhoneCountry.uz => '998',
        PhoneCountry.ge => '995',
        PhoneCountry.tj => '992',
      };

  /// Сколько цифр после кода страны (базово).
  int get nationalLength => nationalLengthFor('');

  /// Полная длина цифр: код страны + национальная часть.
  /// РФ/KZ: строго 11 цифр всего (код 7 + 10 национальных).
  int get fullDigitLength => dialDigits.length + nationalLength;

  int nationalLengthFor(String nationalDigits) {
    switch (this) {
      case PhoneCountry.ru:
      case PhoneCountry.kz:
        return 10;
      case PhoneCountry.uz:
        return uzNationalLength(nationalDigits);
      case PhoneCountry.ge:
        return 9;
      case PhoneCountry.tj:
        return 9;
    }
  }

  String maskForNational(String nationalDigits) {
    switch (this) {
      case PhoneCountry.ru:
      case PhoneCountry.kz:
        return '+7 (000) 000-00-00';
      case PhoneCountry.uz:
        return uzMask(nationalDigits);
      case PhoneCountry.ge:
        return '+995 (000) 00-00-00';
      case PhoneCountry.tj:
        return '+992 (00) 000-00-00';
    }
  }

  int fullDigitLengthFor(String nationalDigits) =>
      dialDigits.length + nationalLengthFor(nationalDigits);
}

/// Ucell/Beeline (90, 91, 93, 94, 99): короче — 9 национальных цифр.
/// Прочие операторы УЗ: до 9, маска с тем же операторским блоком.
int uzNationalLength(String nationalDigits) {
  final op = nationalDigits.length >= 2
      ? nationalDigits.substring(0, 2)
      : nationalDigits;
  // Beeline / Ucell — короткая мобильная маска (2+7).
  if (op == '90' ||
      op == '91' ||
      op == '93' ||
      op == '94' ||
      op == '99') {
    return 9;
  }
  // Остальные мобильные (95, 97, 98, 33…) — тоже 9, но другая группировка.
  if (nationalDigits.length >= 2) return 9;
  return 9;
}

String uzMask(String nationalDigits) {
  final op = nationalDigits.length >= 2
      ? nationalDigits.substring(0, 2)
      : '';
  // Ucell/Beeline короче визуально: +998 (90) 123-45-67
  if (op == '90' ||
      op == '91' ||
      op == '93' ||
      op == '94' ||
      op == '99') {
    return '+998 (00) 000-00-00';
  }
  // Прочие: тот же объём цифр, чуть иная группировка после кода оператора.
  return '+998 (00) 000-0000';
}

/// Определяет страну по набранным цифрам (без маски).
PhoneCountry detectPhoneCountry(String digits) {
  final d = digits.replaceAll(RegExp(r'\D'), '');
  if (d.isEmpty) return PhoneCountry.ru;

  if (d.startsWith('998')) return PhoneCountry.uz;
  if (d.startsWith('995')) return PhoneCountry.ge;
  if (d.startsWith('992')) return PhoneCountry.tj;

  if (d.startsWith('8')) return PhoneCountry.ru;

  if (d.startsWith('7') && d.length >= 2) {
    final second = d[1];
    if (second == '6' || second == '7') return PhoneCountry.kz;
    if (second == '9') return PhoneCountry.ru;
  }

  if (d.startsWith('9')) return PhoneCountry.ru;
  if (d.startsWith('6') || d.startsWith('7')) return PhoneCountry.kz;
  if (d.startsWith('5')) return PhoneCountry.ge;

  return PhoneCountry.ru;
}

/// Нормализация к E.164.
String normalizePhoneE164(String maskedOrRaw, PhoneCountry country) {
  var digits = maskedOrRaw.replaceAll(RegExp(r'\D'), '');
  final code = country.dialDigits;

  if (digits.startsWith(code)) {
    digits = digits.substring(code.length);
  } else if (country == PhoneCountry.ru || country == PhoneCountry.kz) {
    if (digits.startsWith('8') && digits.length >= 11) {
      digits = digits.substring(1);
    }
    if (digits.startsWith('7')) {
      digits = digits.substring(1);
    }
  }

  final maxLen = country.nationalLengthFor(digits);
  if (digits.length > maxLen) {
    digits = digits.substring(0, maxLen);
  }
  return '+$code$digits';
}
