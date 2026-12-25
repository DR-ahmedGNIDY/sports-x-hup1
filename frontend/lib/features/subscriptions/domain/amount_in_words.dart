/// An amount written out, the way a receipt states it so that a digit cannot
/// be added to it later.
String amountInWords(int minor, {required bool arabic}) {
  final pounds = minor ~/ 100;
  final piastres = minor % 100;
  if (arabic) {
    final parts = [
      if (pounds > 0 || piastres == 0)
        _arabicCounted(pounds, 'جنيه', 'جنيهان', 'جنيهات', 'جنيهًا'),
      if (piastres > 0)
        _arabicCounted(piastres, 'قرش', 'قرشان', 'قروش', 'قرشًا'),
    ];
    return '${parts.join(' و')} فقط لا غير';
  }
  final parts = [
    if (pounds > 0 || piastres == 0)
      '${_english(pounds)} ${pounds == 1 ? 'pound' : 'pounds'}',
    if (piastres > 0)
      '${_english(piastres)} ${piastres == 1 ? 'piastre' : 'piastres'}',
  ];
  final text = parts.join(' and ');
  return '${text[0].toUpperCase()}${text.substring(1)} only';
}

const _arabicOnes = [
  'صفر', 'واحد', 'اثنان', 'ثلاثة', 'أربعة', 'خمسة', 'ستة', 'سبعة', //
  'ثمانية', 'تسعة', 'عشرة', 'أحد عشر', 'اثنا عشر', 'ثلاثة عشر',
  'أربعة عشر', 'خمسة عشر', 'ستة عشر', 'سبعة عشر', 'ثمانية عشر', 'تسعة عشر',
];
const _arabicTens = [
  '', '', 'عشرون', 'ثلاثون', 'أربعون', 'خمسون', 'ستون', 'سبعون', //
  'ثمانون', 'تسعون',
];
const _arabicHundreds = [
  '', 'مئة', 'مئتان', 'ثلاثمئة', 'أربعمئة', 'خمسمئة', 'ستمئة', //
  'سبعمئة', 'ثمانمئة', 'تسعمئة',
];

/// [n] of a masculine noun: one, two, 3–10 and 11–99 each take their own
/// form of it, decided by the last two digits.
String _arabicCounted(int n, String one, String two, String few, String many) {
  if (n == 1) return '$one واحد';
  if (n == 2) return two;
  final tail = n % 100;
  final noun = tail >= 3 && tail <= 10
      ? few
      : tail >= 11
      ? many
      : one;
  var words = _arabic(n);
  // "مئتان" and "ألفان" lose their ن right before the noun: مئتا جنيه.
  if (n > 0 && tail == 0 && words.endsWith('ان')) {
    words = words.substring(0, words.length - 1);
  }
  // Likewise a closing "ألفًا" or "مليونًا" its tanween: عشرون ألف جنيه.
  if (words.endsWith('ًا')) words = words.substring(0, words.length - 2);
  return '$words $noun';
}

String _arabic(int n) {
  if (n < 20) return _arabicOnes[n];
  if (n < 100) {
    final ones = n % 10;
    return [if (ones > 0) _arabicOnes[ones], _arabicTens[n ~/ 10]].join(' و');
  }
  if (n < 1000) return _arabicJoin(_arabicHundreds[n ~/ 100], n % 100);
  if (n < 1000000) {
    final thousands = n ~/ 1000;
    return _arabicJoin(
      thousands == 1
          ? 'ألف'
          : _arabicCounted(thousands, 'ألف', 'ألفان', 'آلاف', 'ألفًا'),
      n % 1000,
    );
  }
  final millions = n ~/ 1000000;
  return _arabicJoin(
    millions == 1
        ? 'مليون'
        : _arabicCounted(millions, 'مليون', 'مليونان', 'ملايين', 'مليونًا'),
    n % 1000000,
  );
}

String _arabicJoin(String head, int rest) =>
    rest == 0 ? head : '$head و${_arabic(rest)}';

const _englishOnes = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', //
  'eight', 'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen',
  'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen',
];
const _englishTens = [
  '', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', //
  'eighty', 'ninety',
];

String _english(int n) {
  String join(String head, int rest) =>
      rest == 0 ? head : '$head ${_english(rest)}';
  if (n < 20) return _englishOnes[n];
  if (n < 100) {
    final ones = n % 10;
    return ones == 0
        ? _englishTens[n ~/ 10]
        : '${_englishTens[n ~/ 10]}-${_englishOnes[ones]}';
  }
  if (n < 1000) return join('${_englishOnes[n ~/ 100]} hundred', n % 100);
  if (n < 1000000) return join('${_english(n ~/ 1000)} thousand', n % 1000);
  return join('${_english(n ~/ 1000000)} million', n % 1000000);
}
