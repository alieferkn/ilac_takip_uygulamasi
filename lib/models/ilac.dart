class Ilac {
  int? id;
  String ad;
  int kapsulSayisi;
  String acTokModu;
  List<String> saatler;
  DateTime? sonKullanim;

  Ilac({
    this.id,
    required this.ad,
    required this.kapsulSayisi,
    required this.acTokModu,
    required this.saatler,
    this.sonKullanim,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'kapsulSayisi': kapsulSayisi,
      'acTokModu': acTokModu,
      'saatler': saatler.join(','),
      'sonKullanim': sonKullanim?.toIso8601String(),
    };
  }

  factory Ilac.fromMap(Map<String, dynamic> map) {
    return Ilac(
      id: map['id'] as int?,
      ad: map['ad'] as String,
      kapsulSayisi: (map['kapsulSayisi'] is num) ? map['kapsulSayisi'].toInt() : map['kapsulSayisi'] as int,
      acTokModu: map['acTokModu'] as String,
      saatler: (map['saatler'] as String).split(','),
      sonKullanim: map['sonKullanim'] != null
          ? DateTime.parse(map['sonKullanim'] as String)
          : null,
    );
  }
}