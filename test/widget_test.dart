import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mini_katalog/main.dart';

void main() {
  testWidgets('Mini Katalog temel arayüz testi', (WidgetTester tester) async {
    // Uygulamamızı test ortamında ayağa kaldırıyoruz. (MyApp yerine MiniKatalogApp geldi)
    await tester.pumpWidget(const MiniKatalogApp());

    // Ekranda AppBar başlığımız olan 'Mini Katalog' yazısını bulmasını bekliyoruz.
    expect(find.text('Mini Katalog'), findsWidgets);

    // Ekranda turuncu banner'ımızdaki karşılama mesajını bulmasını bekliyoruz.
    expect(find.text('Kataloğumuza Hoş Geldiniz!'), findsOneWidget);

    // Artık ekranda bir '+' butonu olmadığı için o kısımları sildik.
  });
}
