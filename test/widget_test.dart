import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aracim/main.dart';
import 'package:aracim/models/garage.dart';
import 'package:aracim/services/sample.dart';

void main(){
  testWidgets('Dar ekranda arıza listesi, detay, geri dönüş ve ana menü', (t)async{
    t.view.physicalSize=const Size(375,812);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(Aracim(Garage([sampleCar()])));
    await t.pumpAndSettle();
    expect(find.text('Volkswagen Golf'),findsOneWidget);
    Future<void> tap(String name)async{
      await t.tap(find.text(name).last);
      await t.pumpAndSettle();
      expect(t.takeException(),isNull);
    }
    await tap('Arızalar');
    await tap('Açık');
    expect(find.text('Sağ far yanmıyor'),findsNothing);
    await tap('Klima soğutmuyor');
    expect(find.text('Kayıt detayı'),findsOneWidget);
    await t.pageBack();await t.pumpAndSettle();
    await tap('Bakım');
    expect(find.text('Bakım planı'),findsOneWidget);
    await tap('Giderler');
    expect(find.text('Toplam ödeme'),findsOneWidget);
    await tap('Garaj');
    expect(find.text('Araç ekle'),findsOneWidget);
    await t.tap(find.byTooltip('Hatırlatıcılar'));
    await t.pumpAndSettle();
    expect(find.text('Belge tarihleri'),findsOneWidget);
  });
}

