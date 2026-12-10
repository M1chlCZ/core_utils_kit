import 'package:characters/characters.dart';

const String _mask = '***';
final RegExp _asciiDigit = RegExp(r'^[0-9]$');

/// Groups [iban] into blocks of four characters for display.
///
/// Whitespace of every kind is removed and the text is uppercased, so
/// `CZ6508000000192000145399` and `cz65 0800 0000 1920 0014 5399` both read
/// `CZ65 0800 0000 1920 0014 5399`. A block that would be incomplete stays
/// short, and empty text returns an empty string. Whole characters are kept
/// together, so a character outside the Basic Multilingual Plane is never
/// split.
///
/// The result is a display and log helper. It is not a storage format, not an
/// identifier and not a validation: use [isValidIban] to check an IBAN, and
/// store the original value.
String formatIban(String iban) {
  final String compact = iban.replaceAll(RegExp(r'\s'), '').toUpperCase();
  final List<String> characters = compact.characters.toList();
  final List<String> groups = <String>[];
  for (int start = 0; start < characters.length; start += 4) {
    groups.add(characters.skip(start).take(4).join());
  }
  return groups.join(' ');
}

/// Returns [email] with the local part masked for display.
///
/// The first character of the local part and the whole domain stay readable:
/// `ada@example.com` reads `a***@example.com`. A local part of a single
/// character is masked completely, so `a@example.com` reads `***@example.com`
/// and the address is not revealed. The first character is taken as a whole
/// character, so a combining accent or a surrogate pair stays intact. Empty
/// text returns an empty string, and text that is not `local@domain` returns
/// `***`.
///
/// The result is a display and log helper. It is not a storage format, not an
/// identifier and not a validation: use [isValidEmail] to check an address,
/// and store the original value.
String maskEmail(String email) {
  final String trimmed = email.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  final int at = trimmed.lastIndexOf('@');
  if (at <= 0 || at == trimmed.length - 1) {
    return _mask;
  }
  final Characters local = trimmed.substring(0, at).characters;
  final String domain = trimmed.substring(at + 1);
  if (local.length < 2) {
    return '$_mask@$domain';
  }
  return '${local.first}$_mask@$domain';
}

/// Returns [phone] with every character but the last four digits masked.
///
/// The last four ASCII digits stay readable and every other character becomes
/// `*`, separators included, so the mask keeps the length of the value:
/// `+420 601 123 456` reads `***********3*456` and `+420601123456` reads
/// `*********3456`. A value with four or fewer digits is masked completely, so
/// nothing is revealed. Digits outside ASCII are masked as well, and masking
/// works on whole characters, so a surrogate pair becomes one `*`. Empty text
/// returns an empty string.
///
/// The result is a display and log helper. It is not a storage format, not an
/// identifier and not a validation: use [isValidE164Phone] to check a number,
/// and store the original value.
String maskPhone(String phone) {
  final List<String> characters = phone.trim().characters.toList();
  final List<int> digits = <int>[];
  for (int index = 0; index < characters.length; index++) {
    if (_asciiDigit.hasMatch(characters[index])) {
      digits.add(index);
    }
  }
  final Set<int> visible = digits.length > 4
      ? digits.sublist(digits.length - 4).toSet()
      : const <int>{};
  final StringBuffer buffer = StringBuffer();
  for (int index = 0; index < characters.length; index++) {
    buffer.write(visible.contains(index) ? characters[index] : '*');
  }
  return buffer.toString();
}
