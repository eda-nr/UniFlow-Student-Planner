
class Ders {
  final int? id;
  final String ad;
  final String ogretmen;
  final String gun;
  final String baslangicSaati;
  final String bitisSaati;

  Ders({
    this.id,
    required this.ad,
    required this.ogretmen,
    required this.gun,
    this.baslangicSaati = '',
    this.bitisSaati = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ad': ad,
      'ogretmen': ogretmen,
      'gun': gun,
      'baslangicSaati': baslangicSaati,
      'bitisSaati': bitisSaati,
    };
  }

  factory Ders.fromMap(Map<String, dynamic> map) {
    return Ders(
      id: map['id'],
      ad: map['ad'],
      ogretmen: map['ogretmen'],
      gun: map['gun'],
      baslangicSaati: map['baslangicSaati'] ?? '',
      bitisSaati: map['bitisSaati'] ?? '',
    );
  }
}
