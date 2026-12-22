import 'dart:convert';
import 'package:flutter/foundation.dart';

enum Kind { service, fault, expense, reminder }
const states = ['Çözülmedi', 'Serviste', 'Onarıldı'];
const types = ['Yakıt', 'Otopark', 'Yıkama', 'Diğer'];
const categories = ['Motor', 'Elektrik', 'Klima', 'Fren', 'Yürüyen aksam', 'Kaporta', 'Diğer'];
const months = ['Ocak','Şubat','Mart','Nisan','Mayıs','Haziran','Temmuz','Ağustos','Eylül','Ekim','Kasım','Aralık'];

String two(int n) => n.toString().padLeft(2, '0');
String dateText(DateTime d) => '${two(d.day)}.${two(d.month)}.${d.year}';
DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime get today => day(DateTime.now());
DateTime offset(int days) => DateTime(today.year, today.month, today.day + days);
// Takvim günleri kullanılır. Saat farkları kalan gün sayısını etkilemez.
int remaining(DateTime due, [DateTime? now]) {
  final d = now ?? today;
  return DateTime.utc(due.year,due.month,due.day)
      .difference(DateTime.utc(d.year,d.month,d.day)).inDays;
}
String dateLeft(DateTime d) {
  final n = remaining(d);
  return n == 0 ? 'Bugün' : n > 0 ? '$n gün kaldı' : '${-n} gün geçti';
}
String number(int n) => n.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
String price(int kurus) => '₺${number(kurus ~/ 100)}${kurus % 100 == 0 ? '' : ',${two(kurus % 100)}'}';
int? parseAmount(String raw) {
  final text = raw.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  return int.parse(parts.first)*100 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
}

class Entry {
  final String id, name, notes, category, status, shop;
  final Kind kind;
  final int km, cost, estimate;
  final int? nextKm, litres100;
  final DateTime date;
  final DateTime? nextDate, paid;
  Entry({required this.id, required this.kind, required this.name, required this.date,
    this.km = 0, this.cost = 0, this.estimate = 0, this.category = '',
    this.status = '', this.notes = '', this.shop = '', this.nextKm,
    this.nextDate, this.paid, this.litres100});

  bool get open => kind == Kind.fault && status != states.last;
  bool get planned => nextKm != null || nextDate != null;
  DateTime get billingDate => paid ?? date;
  int get charged => open || kind == Kind.reminder ? 0 : cost;
  String get tag => switch(kind) {
    Kind.service => 'Bakım', Kind.fault => 'Onarım',
    Kind.reminder => 'Hatırlatıcı', Kind.expense => category,
  };

  // 0: süresi doldu, 1: yaklaştı, 2: zaman var, 3: plan yok.
  int priority(int mileage, [DateTime? now]) {
    if (!planned) return 3;
    final kmLeft = nextKm == null ? null : nextKm! - mileage;
    final days = nextDate == null ? null : remaining(nextDate!, now);
    if ((kmLeft != null && kmLeft <= 0) || (days != null && days <= 0)) return 0;
    if ((kmLeft != null && kmLeft <= 500) || (days != null && days <= 30)) return 1;
    return 2;
  }
  String planText(int mileage) {
    final left = (nextKm ?? mileage) - mileage;
    if (!planned) return 'Sonraki bakım planlanmadı';
    return [
      if (nextKm != null) '${number(left.abs())} km ${left < 0 ? 'geçti' : 'kaldı'}',
      if (nextDate != null) dateLeft(nextDate!),
    ].join(' / ');
  }
  Map<String,dynamic> toJson() => {
    'id':id, 'name':name, 'kind':kind.name, 'km':km, 'cost':cost, 'notes':notes,
    'estimate':estimate, 'status':status, 'category':category, 'shop':shop,
    'nextKm':nextKm, 'litres100':litres100, 'date':date.toIso8601String(),
    'nextDate':nextDate?.toIso8601String(), 'paid':paid?.toIso8601String(),
  };
  factory Entry.from(Map<String,dynamic> m) => Entry(
    id:m['id'], name:m['name'], kind:Kind.values.byName(m['kind']),
    km:m['km'], cost:m['cost'], notes:m['notes'], category:m['category'],
    status:m['status'], estimate:m['estimate'], shop:m['shop'], nextKm:m['nextKm'],
    litres100:m['litres100'], date:DateTime.parse(m['date']),
    nextDate:DateTime.tryParse(m['nextDate'] ?? ''), paid:DateTime.tryParse(m['paid'] ?? ''),
  );
}

class Car {
  final String brand, model, plate, fuel, gear, motor;
  final String? photo;
  final bool demo;
  final int year;
  int km;
  final List<Entry> entries;
  Car({required this.brand, required this.model, required this.year, required this.km,
      this.plate='', this.fuel='Benzin', this.gear='Manuel', this.motor='',
      this.photo, this.demo=false, List<Entry>? records}) : entries = records ?? [];
  String get title => '$brand $model';
  int get minimumKm => entries.fold<int>(0, (k,e) => e.km > k ? e.km : k);
  List<Entry> of(Kind kind) => entries.where((e) => e.kind == kind).toList();
  List<Entry> get history => entries.where((e) => e.kind != Kind.reminder).toList();
  List<Entry> get dates => of(Kind.reminder)..sort((a,b)=>a.date.compareTo(b.date));
  int get faults => entries.where((e) => e.open).length;
  // Aynı bakıma ait yalnızca en son kayıt yeni planı belirler.
  List<Entry> get plans {
    final latest = <String,Entry>{};
    for (final e in of(Kind.service)) {
      final key = e.name.trim().replaceAll('İ','i').replaceAll('I','ı').toLowerCase();
      if (latest[key] == null || latest[key]!.date.isBefore(e.date)) latest[key]=e;
    }
    return latest.values.toList()..sort((a,b) {
      final order = a.priority(km).compareTo(b.priority(km));
      if (order != 0) return order;
      final byKm = (a.nextKm ?? 10000000).compareTo(b.nextKm ?? 10000000);
      return byKm != 0 ? byKm : (a.nextDate ?? DateTime(9999)).compareTo(b.nextDate ?? DateTime(9999));
    });
  }
  List<Entry> bills(DateTime month) => entries.where((e) =>
    e.charged > 0 && e.billingDate.month == month.month && e.billingDate.year == month.year
  ).toList()..sort((a,b)=>b.billingDate.compareTo(a.billingDate));
  int total(DateTime month) => bills(month).fold<int>(0,(sum,e)=>sum+e.charged);
  void put(Entry e) {
    entries.removeWhere((old)=>old.id == e.id);
    entries.insert(0,e);
    // Tarih eşitse kullanıcının en son kaydettiği işlem önce gelir.
    final order = {for(final (i,item) in entries.indexed) item.id:i};
    if (km < e.km) km = e.km;
    entries.sort((a,b){
      final d = b.date.compareTo(a.date);
      return d != 0 ? d : order[a.id]!.compareTo(order[b.id]!);
    });
  }
  Map<String,dynamic> toJson()=>{'brand':brand,'model':model,'plate':plate,'fuel':fuel,'gear':gear,
    'year':year,'km':km,'motor':motor,'photo':photo,'demo':demo,'entries':entries.map((e)=>e.toJson()).toList()};
  factory Car.from(Map<String,dynamic> m)=>Car(brand:m['brand'],model:m['model'],plate:m['plate'],
    year:m['year'], fuel:m['fuel'], gear:m['gear'], km:m['km'], motor:m['motor'], photo:m['photo'], demo:m['demo']??false,
    records:(m['entries'] as List).map((r)=>Entry.from(r)).toList());
}

class Garage extends ChangeNotifier {
  final List<Car> cars;
  int selected;
  final Future<void> Function(String)? writer;
  String? warning;
  Future<void> _pending = Future.value();
  Garage(this.cars, {this.selected=0,this.writer});
  Car get car => cars[selected];
  String encode() => jsonEncode({'selected':selected,'cars':cars.map((v)=>v.toJson()).toList()});
  factory Garage.decode(String text,{Future<void> Function(String)? writer}) {
    final m = jsonDecode(text);
    final list = (m['cars'] as List).map((v)=>Car.from(v)).toList();
    if (list.isEmpty || m['selected'] < 0 || m['selected'] >= list.length) {
      throw const FormatException('Garaj verisi geçersiz');
    }
    return Garage(list, selected:m['selected'],writer:writer);
  }
  void changed() {
    notifyListeners();
    if (writer == null) return;
    final snapshot = encode();
    _pending = _pending.then((_) async {
      try {
        await writer!(snapshot);
        if (warning != null) {warning=null;notifyListeners();}
      } catch (_) {
        warning='Kayıt cihazda saklanamadı. Depolama alanını kontrol et.';
        notifyListeners();
      }
    });
  }
}

