import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'kisi.dart';

class Db {
  static Future<Database> open() async {
    var yol = join(await getDatabasesPath(), "sozler.db");
    var db = await openDatabase(
      yol,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          "CREATE TABLE if not exists kisiler("
          "id INTEGER PRIMARY KEY AUTOINCREMENT, "
          "ad TEXT, soz TEXT, resim TEXT, yas INTEGER)",
        );
      },
    );
    return db;
  }

  static Future<int> ekle(Kisi eklenecek) async {
    var db = await open();
    return db.insert("kisiler", eklenecek.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<int> update(Kisi kisi) async {
    var db = await open();
    return db.update("kisiler", kisi.toMap(),
        where: "id=?",
        whereArgs: [kisi.id],
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static Future<void> sil(int id) async {
    var db = await open();
    await db.delete("kisiler", where: "id=?", whereArgs: [id]);
  }

  static Future<List<Kisi>> getAll() async {
    var db = await open();
    
    /*
    var liste = await db.query("kisiler");
    List<Kisi> kisiListesi = [];
    for(var eleman in liste){
      var kisi = Kisi.fromMap(eleman);
      kisiListesi.add(kisi);
    }
    return kisiListesi;
    */    
    var kayitlar = await db.query("kisiler", orderBy: "ad");
    return kayitlar.map((x)=> Kisi.fromMap(x)).toList();
  }
}
