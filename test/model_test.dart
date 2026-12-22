import 'package:flutter_test/flutter_test.dart';
import 'package:aracim/models/garage.dart';

void main(){
  late Car car;
  final d=DateTime(2026,12,21);
  setUp(()=>car=Car(brand:'Örnek',model:'A',year:2020,km:10000));
  test('Kuruş hesabı iki ondalık basamağı korur',(){
    expect(parseAmount('12,50'),1250);
    expect(parseAmount('12.5'),1250);
    expect(parseAmount('-12'),isNull);
    expect(parseAmount('1.005'),isNull);
    expect(price(345050),'₺3.450,50');
  });
  test('Tarih ve kilometre sınırlarından önce gelen esas alınır',(){
    final e=Entry(id:'1',kind:Kind.service,name:'Motor yağı',km:9000,date:d,
        nextKm:10501,nextDate:DateTime(2027,1,21));
    expect(e.priority(10000,d),2);
    expect(e.priority(10001,d),1);
    expect(e.priority(10501,d),0);
    expect(e.priority(10000,DateTime(2026,12,22)),1);
    expect(e.priority(10000,DateTime(2027,1,21)),0);
  });
  test('Aynı bakımın önceki kaydı geçmişte görünür ve planı yenilenir',(){
    car.put(Entry(id:'1',kind:Kind.service,name:'Hava filtresi',date:d,nextKm:11000,cost:1000));
    car.put(Entry(id:'2',kind:Kind.service,name:'HAVA FİLTRESİ',date:d,nextKm:20000,cost:2000));
    expect(car.plans.single.nextKm,20000);
    expect(car.history.length,2);
    expect(car.total(d),3000);
  });
  test('Tahmin ödeme değildir, onarım yalnızca ödeme ayına yazılır',(){
    final jan=DateTime(2027,1,3);
    Entry fault(String status,int cost)=>Entry(id:'f',kind:Kind.fault,name:'Klima',
      date:d,status:status,cost:cost,estimate:300000,paid:jan);
    car.put(fault('Serviste',60000));
    expect(car.total(jan),0);
    expect(car.faults,1);
    car.put(fault('Onarıldı',240000));
    car.put(fault('Onarıldı',250000));
    expect(car.faults,0);
    expect(car.total(jan),250000);
    expect(car.total(d),0);
    expect(car.entries.length,1);
  });
  test('Araç ve kayıtlar birbirinden bağımsızdır, JSON dönüşümü kayıpsızdır',(){
    car.put(Entry(id:'b',kind:Kind.expense,name:'Benzin',date:d,cost:125000,km:10150));
    final g=Garage([car,Car(brand:'Diğer',model:'B',year:2018,km:1000)],selected:1);
    final copy=Garage.decode(g.encode());
    expect(copy.car.total(d),0);
    expect(copy.cars.first.total(d),125000);
    expect(copy.cars.first.km,10150);
    expect(copy.encode(),g.encode());
  });
}

