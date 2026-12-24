import 'package:flutter_test/flutter_test.dart';
import 'package:gold_market/src/models.dart';
import 'package:gold_market/src/reviews_screen.dart';
import 'package:gold_market/src/store.dart';

void main() {
  final st = Store.i;

  testWidgets('التقييم بعد إتمام الشراء فقط، ومرة واحدة لكل حجز', (t) async {
    final item = st.items.first;
    final shop = st.shop(item.shopId);
    final before = st.ratingCount(shop);
    final b = st.book(item);
    await t.pump(const Duration(seconds: 5));
    expect(b.status, BookingStatus.accepted);

    st.addReview(b, 5, '');
    expect(st.ratingCount(shop), before, reason: 'لا تقييم قبل الشراء');
    expect(st.reviewable(shop.id), isNull);

    st.complete(b);
    expect(st.reviewable(shop.id), b);
    st.addReview(b, 1, 'تعليق');
    st.addReview(b, 5, '');
    expect(st.ratingCount(shop), before + 1);
    expect(st.rating(shop), closeTo((shop.rating * before + 1) / (before + 1), 1e-9));
    expect(st.reviewable(shop.id), isNull);
  });

  test('صيغة عدد التقييمات', () {
    expect(ratingCountLabel(1), 'تقييم واحد');
    expect(ratingCountLabel(5), '5 تقييمات');
    expect(ratingCountLabel(126), '126 تقييمًا');
    expect(ratingCountLabel(100), '100 تقييم');
  });
}
