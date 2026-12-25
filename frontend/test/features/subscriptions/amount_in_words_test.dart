import 'package:flutter_test/flutter_test.dart';
import 'package:sport_x_hub/features/subscriptions/domain/amount_in_words.dart';

void main() {
  test('Arabic', () {
    String words(int pounds, [int piastres = 0]) =>
        amountInWords(pounds * 100 + piastres, arabic: true);
    const only = ' فقط لا غير';
    expect(words(1), 'جنيه واحد$only');
    expect(words(2), 'جنيهان$only');
    expect(words(5), 'خمسة جنيهات$only');
    expect(words(12), 'اثنا عشر جنيهًا$only');
    expect(words(100), 'مئة جنيه$only');
    expect(words(200), 'مئتا جنيه$only');
    expect(words(250), 'مئتان وخمسون جنيهًا$only');
    expect(words(305), 'ثلاثمئة وخمسة جنيهات$only');
    expect(words(1000), 'ألف جنيه$only');
    expect(words(2000), 'ألفا جنيه$only');
    expect(words(3450), 'ثلاثة آلاف وأربعمئة وخمسون جنيهًا$only');
    expect(words(15000), 'خمسة عشر ألف جنيه$only');
    expect(words(200000), 'مئتا ألف جنيه$only');
    expect(words(250, 50), 'مئتان وخمسون جنيهًا وخمسون قرشًا$only');
    expect(words(0, 5), 'خمسة قروش$only');
  });

  test('English', () {
    expect(
      amountInWords(25000, arabic: false),
      'Two hundred fifty pounds only',
    );
    expect(amountInWords(100, arabic: false), 'One pound only');
    expect(
      amountInWords(1234550, arabic: false),
      'Twelve thousand three hundred forty-five pounds and fifty piastres only',
    );
  });
}
