import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/garage.dart';
import 'sample.dart';

/// Tek kullanıcı, küçük veri kümesi. Gizli bilgiler bir sunucuya iletilmez.
Future<Garage> loadGarage() async {
  const key = 'boru_aracim_v1';
  late final Future<void> Function(String) save;
  String? value;
  if (kIsWeb) {
    final prefs = await SharedPreferences.getInstance();
    value = prefs.getString(key);
    save = (text) async {
      if (!await prefs.setString(key, text)) throw StateError('Yazma hatası');
    };
  } else {
    final db = await openDatabase('aracim.db', version:1, onCreate:(db,version) async {
      await db.execute('CREATE TABLE garage (id INTEGER PRIMARY KEY, body TEXT NOT NULL)');
    });
    final rows = await db.query('garage', where:'id = ?', whereArgs:[1]);
    if (rows.isNotEmpty) value = rows.first['body'] as String;
    save = (text) async {
      await db.insert('garage',{'id':1,'body':text},conflictAlgorithm:ConflictAlgorithm.replace);
    };
  }
  if (value != null) return Garage.decode(value,writer:save);
  final app = Garage([sampleCar()],writer:save);
  await save(app.encode());
  return app;
}

