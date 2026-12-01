import 'dart:io';

import 'package:hafta8/kayit.dart';

class DosyaIslem {
  static Future<void> yaz(List<Kayit> liste) async {
    var stringListesi = liste.map((x) => "${x.adSoyad}-${x.yas}").toList();
    var stringSonuc = "";
    for (var str in stringListesi) {
      stringSonuc += "$str\n";
    }
    var dosya = File("/Users/emirozturk/Desktop/kayitlar.txt");
    await dosya.writeAsString(stringSonuc);
  }

  static Future<List<Kayit>> oku() async {
    var dosya = File("/Users/emirozturk/Desktop/kayitlar.txt");
    if (!await dosya.exists()) return [];
    List<String> kayitListesi = await dosya.readAsLines();
    /*
    List<Kayit> dondurulecek = [];
    for(var kayit in kayitListesi){
      var parcalar = kayit.split("-");
      var ad = parcalar[0];
      var yas = int.parse(parcalar[1]);
      var yeniKayit = Kayit(ad,yas);
      dondurulecek.add(yeniKayit);
    }
    return dondurulecek;
    */

    return kayitListesi
        .map((x) => Kayit(x.split("-")[0], int.parse(x.split("-")[1])))
        .toList();
  }
}
