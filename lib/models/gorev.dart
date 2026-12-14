class Gorev {
  final int? id;
  final int dersId;
  final String baslik;
  final String aciklama;
  final String tur;
  final DateTime teslimTarihi;
  final bool tamamlandi;

  Gorev({
    this.id,
    required this.dersId,
    required this.baslik,
    required this.aciklama,
    required this.tur,
    required this.teslimTarihi,
    this.tamamlandi = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'dersId': dersId, 'baslik': baslik,
    'aciklama': aciklama, 'tur': tur,
    'teslimTarihi': teslimTarihi.toIso8601String(),
    'tamamlandi': tamamlandi ? 1 : 0,
  };
  factory Gorev.fromMap(Map<String, dynamic> m) => Gorev(
    id: m['id'] as int, dersId: m['dersId'] as int,
    baslik: m['baslik'] as String, aciklama: m['aciklama'] as String,
    tur: m['tur'] as String,
    teslimTarihi: DateTime.parse(m['teslimTarihi'] as String),
    tamamlandi: m['tamamlandi'] == 1,
  );
}
