const String _westernDigits = '0123456789';
const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

String toArabicNumbers(num number) => toArabicDigits(number.toString());

String toArabicDigits(String value) {
  return value.split('').map((character) {
    final index = _westernDigits.indexOf(character);

    if (index == -1) {
      return character;
    }

    return _arabicDigits[index];
  }).join();
}
