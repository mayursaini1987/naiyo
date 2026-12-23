import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/features/consumer/home/data/models/haircut_price.dart';
import 'package:naiyo/features/consumer/home/data/models/salon_studio_model.dart';

void main() {
  test('uses the matching haircut base price and ignores other services', () {
    final studio = SalonStudioModel.fromJson({
      'id': '1',
      'avg_haircut_price': 999,
      'services': [
        {
          'name': 'Haircut',
          'gender': 'male',
          'base_price': '250.50',
          'price': 300,
        },
        {'name': "Women\u0027s Hair Cut", 'base_price': 450},
        {'name': 'Beard trim', 'gender': 'female', 'base_price': 100},
        {'name': 'Haircut', 'gender': 'unisex', 'base_price': 500},
      ],
    });
    expect(HaircutPrice.forGender(studio.haircutPrices, 'Male'), 250.5);
    expect(HaircutPrice.forGender(studio.haircutPrices, ' female '), 450);
    expect(HaircutPrice.forGender(studio.haircutPrices, null), 500);
  });

  test('does not substitute another gender or an average', () {
    final studio = SalonStudioModel.fromJson({
      'avg_haircut_price': 100,
      'services': [
        {'name': 'Men Haircut', 'price': 200},
        {'name': 'Haircut', 'gender': 'female', 'base_price': 'invalid'},
      ],
    });
    expect(HaircutPrice.forGender(studio.haircutPrices, 'Female'), isNull);
    expect(HaircutPrice.forGender(studio.haircutPrices, null), isNull);
  });
}
