import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';

import 'phone_country.dart';

/// Поле телефона с динамической маской и автосменой флага по цифрам.
class PhoneInputField extends StatefulWidget {
  const PhoneInputField({
    super.key,
    required this.controller,
    this.labelText,
  });

  final TextEditingController controller;
  final String? labelText;

  @override
  State<PhoneInputField> createState() => PhoneInputFieldState();
}

class PhoneInputFieldState extends State<PhoneInputField> {
  PhoneCountry _country = PhoneCountry.ru;
  late MaskedInputFormatter _formatter;
  bool _busy = false;
  String _activeMask = PhoneCountry.ru.mask;

  PhoneCountry get country => _country;

  String get normalizedPhone =>
      normalizePhoneE164(widget.controller.text, _country);

  String get _nationalDigits {
    final digits = toNumericString(
      widget.controller.text,
      allowAllZeroes: true,
    );
    return _nationalPart(digits, _country);
  }

  @override
  void initState() {
    super.initState();
    _activeMask = _country.maskForNational('');
    _formatter = MaskedInputFormatter(_activeMask);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (_busy) return;
    final digits = toNumericString(
      widget.controller.text,
      allowAllZeroes: true,
    );
    final detected = detectPhoneCountry(digits);
    if (detected != _country) {
      _switchCountry(detected, rewriteText: true);
      return;
    }
    if (_country == PhoneCountry.uz) {
      final national = _nationalPart(digits, _country);
      final nextMask = _country.maskForNational(national);
      if (nextMask != _activeMask) {
        _busy = true;
        setState(() {
          _activeMask = nextMask;
          _formatter = MaskedInputFormatter(nextMask);
        });
        final withCode = '${_country.dialDigits}$national';
        final masked = _applyMask(nextMask, withCode);
        widget.controller.value = TextEditingValue(
          text: masked,
          selection: TextSelection.collapsed(offset: masked.length),
        );
        _busy = false;
      }
    }
  }

  void _switchCountry(PhoneCountry next, {required bool rewriteText}) {
    final digits = toNumericString(
      widget.controller.text,
      allowAllZeroes: true,
    );
    final national = rewriteText && digits.isNotEmpty
        ? _nationalPart(digits, next)
        : '';
    final nextMask = next.maskForNational(national);
    _busy = true;
    setState(() {
      _country = next;
      _activeMask = nextMask;
      _formatter = MaskedInputFormatter(nextMask);
    });
    if (rewriteText && digits.isNotEmpty) {
      final capped = national.length > next.nationalLengthFor(national)
          ? national.substring(0, next.nationalLengthFor(national))
          : national;
      final withCode = '${next.dialDigits}$capped';
      final masked = _applyMask(nextMask, withCode);
      widget.controller.value = TextEditingValue(
        text: masked,
        selection: TextSelection.collapsed(offset: masked.length),
      );
    }
    _busy = false;
  }

  void _clearKeepingPrefix() {
    final prefix = _applyMask(
      _country.maskForNational(''),
      _country.dialDigits,
    );
    _busy = true;
    setState(() {
      _activeMask = _country.maskForNational('');
      _formatter = MaskedInputFormatter(_activeMask);
    });
    widget.controller.value = TextEditingValue(
      text: prefix,
      selection: TextSelection.collapsed(offset: prefix.length),
    );
    _busy = false;
  }

  String _nationalPart(String digits, PhoneCountry country) {
    var d = digits;
    final code = country.dialDigits;
    if (d.startsWith(code)) {
      d = d.substring(code.length);
    } else if (country == PhoneCountry.ru || country == PhoneCountry.kz) {
      if (d.startsWith('8') && d.length > 1) d = d.substring(1);
      if (d.startsWith('7')) d = d.substring(1);
    }
    final maxLen = country.nationalLengthFor(d);
    if (d.length > maxLen) {
      d = d.substring(0, maxLen);
    }
    return d;
  }

  String _applyMask(String mask, String digits) {
    final out = StringBuffer();
    var di = 0;
    for (var i = 0; i < mask.length; i++) {
      final m = mask[i];
      if (m == '0') {
        if (di >= digits.length) break;
        out.write(digits[di++]);
      } else {
        if (di == 0 && m != '+') {
          out.write(m);
          continue;
        }
        if (di >= digits.length) break;
        out.write(m);
      }
    }
    return out.toString();
  }

  @override
  Widget build(BuildContext context) {
    final hasExtra = _nationalDigits.isNotEmpty;

    return TextFormField(
      key: ValueKey('${_country}_$_activeMask'),
      controller: widget.controller,
      keyboardType: TextInputType.phone,
      inputFormatters: [_formatter],
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: PopupMenuButton<PhoneCountry>(
          tooltip: 'Страна',
          onSelected: (c) => _switchCountry(c, rewriteText: true),
          itemBuilder: (context) => PhoneCountry.values
              .map(
                (c) => PopupMenuItem(
                  value: c,
                  child: Text('${c.flag}  ${c.label}'),
                ),
              )
              .toList(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_country.flag, style: const TextStyle(fontSize: 22)),
                const Icon(Icons.arrow_drop_down, size: 18),
              ],
            ),
          ),
        ),
        suffixIcon: hasExtra
            ? IconButton(
                tooltip: 'Очистить',
                onPressed: _clearKeepingPrefix,
                icon: const Icon(Icons.clear),
              )
            : null,
        hintText: switch (_country) {
          PhoneCountry.ru => '+7 (900) 123-45-67',
          PhoneCountry.kz => '+7 (700) 123-45-67',
          PhoneCountry.uz => '+998 (90) 123-45-67',
          PhoneCountry.ge => '+995 (555) 12-34-56',
          PhoneCountry.tj => '+992 (90) 123-45-67',
        },
        helperText: _country == PhoneCountry.ru
            ? '${_country.label} · 11 цифр'
            : _country.label,
      ),
      validator: (_) {
        final digits = toNumericString(normalizedPhone, allowAllZeroes: true);
        final national = _nationalDigits;
        final requiredLen = _country.fullDigitLengthFor(national);
        // РФ: строго 11 цифр (код + номер).
        if (_country == PhoneCountry.ru || _country == PhoneCountry.kz) {
          if (digits.length != 11) {
            return 'Введите полный номер (11 цифр)';
          }
          return null;
        }
        if (digits.length < requiredLen) {
          return 'Введите полный номер телефона';
        }
        return null;
      },
    );
  }
}
