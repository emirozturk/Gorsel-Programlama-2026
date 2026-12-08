class Kisi {
  int? id;
  String? ad;
  String? soz;
  String? resim;
  int? yas;

  Kisi(this.id, this.ad, this.soz, this.resim, this.yas);

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "ad": ad,
      "soz": soz,
      "resim": resim,
      "yas": yas,
    };
  }

  Kisi.fromMap(Map<String, dynamic> map) {
    id = map["id"];
    ad = map["ad"];
    soz = map["soz"];
    resim = map["resim"];
    yas = map["yas"];
  }
}
