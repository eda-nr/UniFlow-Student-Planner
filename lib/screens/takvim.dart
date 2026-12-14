
import 'package:flutter/material.dart';
import '../database/veritabani.dart';
import '../models/gorev.dart';

class OnemliGun {
  final String ad;
  final String tur;
  final Color renk;

  const OnemliGun(this.ad, this.tur, this.renk);
}

class Takvim extends StatefulWidget {
  const Takvim({super.key});

  @override
  State<Takvim> createState() => _TakvimState();
}

class _TakvimState extends State<Takvim> {
  DateTime? secili;
  late DateTime ay;

  List<Gorev> gorevler = [];

  bool yukleniyor = true;
  String? hata;

  final List<String> aylar = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  final List<String> haftaGunleri = [
    'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz',
  ];

  static const Color resmiTatilRengi = Color(0xFFDC2626);
  static const Color diniBayramRengi = Color(0xFF059669);
  static const Color onemliGunRengi = Color(0xFFD97706);

  final Map<String, OnemliGun> sabitGunler = {
    '1-1': const OnemliGun(
      'Yılbaşı',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '2-14': const OnemliGun(
      'Sevgililer Günü',
      'Önemli Gün',
      onemliGunRengi,
    ),
    '3-8': const OnemliGun(
      'Dünya Kadınlar Günü',
      'Önemli Gün',
      onemliGunRengi,
    ),
    '3-18': const OnemliGun(
      'Çanakkale Zaferi',
      'Anma Günü',
      onemliGunRengi,
    ),
    '4-23': const OnemliGun(
      'Ulusal Egemenlik ve Çocuk Bayramı',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '5-1': const OnemliGun(
      'Emek ve Dayanışma Günü',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '5-19': const OnemliGun(
      'Atatürk’ü Anma, Gençlik ve Spor Bayramı',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '7-15': const OnemliGun(
      'Demokrasi ve Millî Birlik Günü',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '8-30': const OnemliGun(
      'Zafer Bayramı',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '10-28': const OnemliGun(
      'Cumhuriyet Bayramı Arifesi',
      'Saat 13.00 sonrası resmî tatil',
      resmiTatilRengi,
    ),
    '10-29': const OnemliGun(
      'Cumhuriyet Bayramı',
      'Resmî Tatil',
      resmiTatilRengi,
    ),
    '11-10': const OnemliGun(
      'Atatürk’ü Anma Günü',
      'Anma Günü',
      onemliGunRengi,
    ),
    '11-24': const OnemliGun(
      'Öğretmenler Günü',
      'Önemli Gün',
      onemliGunRengi,
    ),
    '12-3': const OnemliGun(
      'Dünya Engelliler Günü',
      'Önemli Gün',
      onemliGunRengi,
    ),
    '12-10': const OnemliGun(
      'Dünya İnsan Hakları Günü',
      'Önemli Gün',
      onemliGunRengi,
    ),
  };

  final Map<String, OnemliGun> diniGunler = {
    '2026-3-19': const OnemliGun(
      'Ramazan Bayramı Arifesi',
      'Saat 13.00 sonrası resmî tatil',
      diniBayramRengi,
    ),
    '2026-3-20': const OnemliGun(
      'Ramazan Bayramı 1. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2026-3-21': const OnemliGun(
      'Ramazan Bayramı 2. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2026-3-22': const OnemliGun(
      'Ramazan Bayramı 3. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2026-5-26': const OnemliGun(
      'Kurban Bayramı Arifesi',
      'Saat 13.00 sonrası resmî tatil',
      diniBayramRengi,
    ),
    '2026-5-27': const OnemliGun(
      'Kurban Bayramı 1. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2026-5-28': const OnemliGun(
      'Kurban Bayramı 2. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2026-5-29': const OnemliGun(
      'Kurban Bayramı 3. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2026-5-30': const OnemliGun(
      'Kurban Bayramı 4. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-3-8': const OnemliGun(
      'Ramazan Bayramı Arifesi',
      'Saat 13.00 sonrası resmî tatil',
      diniBayramRengi,
    ),
    '2027-3-9': const OnemliGun(
      'Ramazan Bayramı 1. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-3-10': const OnemliGun(
      'Ramazan Bayramı 2. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-3-11': const OnemliGun(
      'Ramazan Bayramı 3. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-5-15': const OnemliGun(
      'Kurban Bayramı Arifesi',
      'Saat 13.00 sonrası resmî tatil',
      diniBayramRengi,
    ),
    '2027-5-16': const OnemliGun(
      'Kurban Bayramı 1. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-5-17': const OnemliGun(
      'Kurban Bayramı 2. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-5-18': const OnemliGun(
      'Kurban Bayramı 3. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
    '2027-5-19': const OnemliGun(
      'Kurban Bayramı 4. Gün',
      'Dinî Bayram • Resmî Tatil',
      diniBayramRengi,
    ),
  };

  @override
  void initState() {
    super.initState();

    final bugun = DateTime.now();
    ay = DateTime(bugun.year, bugun.month);

    yukle();
  }

  Future<void> yukle() async {
    try {
      final kayitlar =
      await Veritabani.gorevleriGetir();

      if (!mounted) return;

      setState(() {
        gorevler = kayitlar;
        yukleniyor = false;
        hata = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          yukleniyor = false;
          hata = 'Takvim yüklenemedi.';
        });
      }
    }
  }

  bool ayniGun(DateTime birinci, DateTime ikinci) {
    return birinci.year == ikinci.year &&
        birinci.month == ikinci.month &&
        birinci.day == ikinci.day;
  }

  DateTime pazarHesapla(int yil, int ay, int sira) {
    final ilkGun = DateTime(yil, ay, 1);

    final fark =
        (DateTime.sunday - ilkGun.weekday + 7) % 7;

    return DateTime(
      yil,
      ay,
      1 + fark + (sira - 1) * 7,
    );
  }

  List<OnemliGun> gununOnemliGunleri(DateTime tarih) {
    List<OnemliGun> liste = [];

    final sabitAnahtar =
        '${tarih.month}-${tarih.day}';

    final diniAnahtar =
        '${tarih.year}-${tarih.month}-${tarih.day}';

    if (sabitGunler.containsKey(sabitAnahtar)) {
      liste.add(sabitGunler[sabitAnahtar]!);
    }

    if (diniGunler.containsKey(diniAnahtar)) {
      liste.add(diniGunler[diniAnahtar]!);
    }

    final annelerGunu =
    pazarHesapla(tarih.year, 5, 2);

    if (ayniGun(tarih, annelerGunu)) {
      liste.add(
        const OnemliGun(
          'Anneler Günü',
          'Önemli Gün',
          onemliGunRengi,
        ),
      );
    }

    final babalarGunu =
    pazarHesapla(tarih.year, 6, 3);

    if (ayniGun(tarih, babalarGunu)) {
      liste.add(
        const OnemliGun(
          'Babalar Günü',
          'Önemli Gün',
          onemliGunRengi,
        ),
      );
    }

    return liste;
  }

  void ayDegistir(int fark) {
    setState(() {
      ay = DateTime(ay.year, ay.month + fark);
      secili = null;
    });
  }

  void buguneDon() {
    final bugun = DateTime.now();

    setState(() {
      ay = DateTime(bugun.year, bugun.month);
      secili = null;
    });
  }

  void gunSec(DateTime tarih) {
    setState(() {
      if (secili != null &&
          ayniGun(secili!, tarih)) {
        secili = null;
      } else {
        secili = tarih;
      }
    });
  }

  List<Gorev> gununGorevleri(DateTime tarih) {
    return gorevler.where((gorev) {
      return ayniGun(gorev.teslimTarihi, tarih);
    }).toList();
  }

  Color gorevRengi(Gorev gorev) {
    if (gorev.tamamlandi) {
      return const Color(0xFF059669);
    }

    switch (gorev.tur) {
      case 'Ödev':
        return const Color(0xFF4F46E5);

      case 'Proje':
        return const Color(0xFF7C3AED);

      case 'Vize':
      case 'Final':
      case 'Bütünleme':
        return const Color(0xFFDC2626);

      case 'Quiz':
        return const Color(0xFFD97706);

      default:
        return const Color(0xFF4F46E5);
    }
  }

  Widget ayBasligi() {
    return Row(
      mainAxisAlignment:
      MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: 'Önceki ay',
          onPressed: () {
            ayDegistir(-1);
          },
          icon: const Icon(
            Icons.chevron_left,
            color: Color(0xFF4F46E5),
          ),
        ),
        Text(
          '${aylar[ay.month - 1]} ${ay.year}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          tooltip: 'Sonraki ay',
          onPressed: () {
            ayDegistir(1);
          },
          icon: const Icon(
            Icons.chevron_right,
            color: Color(0xFF4F46E5),
          ),
        ),
      ],
    );
  }

  Widget haftaBasliklari() {
    return Row(
      children: haftaGunleri.map((gun) {
        return Expanded(
          child: Center(
            child: Text(
              gun,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget miniEtiket(
      String baslik,
      Color renk, {
        bool tamamlandi = false,
      }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(
        horizontal: 2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: renk.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        baslik,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 9,
          color: renk,
          fontWeight: FontWeight.w600,
          decoration: tamamlandi
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
    );
  }

  Widget gunKutusu(int gun, int gunSayisi) {
    if (gun < 1 || gun > gunSayisi) {
      return const Expanded(
        child: SizedBox(height: 76),
      );
    }

    final tarih = DateTime(ay.year, ay.month, gun);

    final liste = gununGorevleri(tarih);
    final onemliGunler = gununOnemliGunleri(tarih);

    final toplam = liste.length + onemliGunler.length;

    final aktif =
        secili != null && ayniGun(secili!, tarih);

    final bugun = ayniGun(tarih, DateTime.now());

    final Color gunRengi = onemliGunler.isNotEmpty
        ? onemliGunler.first.renk
        : const Color(0xFF334155);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: () {
            gunSec(tarih);
          },
          child: Container(
            height: 76,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: aktif
                  ? const Color(0xFFE8EAFB)
                  : onemliGunler.isNotEmpty
                  ? gunRengi.withOpacity(0.05)
                  : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: aktif || bugun
                    ? const Color(0xFF4F46E5)
                    : onemliGunler.isNotEmpty
                    ? gunRengi.withOpacity(0.4)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  '$gun',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: aktif ||
                        bugun ||
                        onemliGunler.isNotEmpty
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: aktif || bugun
                        ? const Color(0xFF4F46E5)
                        : gunRengi,
                  ),
                ),
                const SizedBox(height: 3),
                if (toplam > 0)
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: onemliGunler.isNotEmpty
                              ? miniEtiket(
                            onemliGunler.first.ad,
                            onemliGunler.first.renk,
                          )
                              : miniEtiket(
                            liste.first.baslik,
                            gorevRengi(liste.first),
                            tamamlandi:
                            liste.first.tamamlandi,
                          ),
                        ),
                        if (toplam > 1)
                          Text(
                            '+${toplam - 1}',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4F46E5),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget detayliOnemliGun(OnemliGun gun) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: gun.renk.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.celebration_outlined,
            color: gun.renk,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  gun.ad,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gun.tur,
                  style: TextStyle(
                    fontSize: 11,
                    color: gun.renk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget detayliGorev(Gorev gorev) {
    final renk = gorevRengi(gorev);

    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            gorev.tamamlandi
                ? Icons.check_circle
                : Icons.event_note,
            color: renk,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  gorev.baslik,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${gorev.tur} • '
                      '${gorev.tamamlandi ? "Tamamlandı" : "Bekliyor"}',
                  style: TextStyle(
                    fontSize: 11,
                    color: renk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget genisleyenBolum() {
    if (secili == null) {
      return const SizedBox.shrink();
    }

    final tarih = secili!;
    final liste = gununGorevleri(tarih);
    final onemliGunler = gununOnemliGunleri(tarih);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EAFB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${tarih.day} ${aylar[tarih.month - 1]}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4F46E5),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Kapat',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                padding: EdgeInsets.zero,
                onPressed: () {
                  setState(() {
                    secili = null;
                  });
                },
                icon: const Icon(
                  Icons.expand_less,
                  color: Color(0xFF4F46E5),
                ),
              ),
            ],
          ),
          if (onemliGunler.isNotEmpty) ...[
            const Text(
              'Önemli Günler',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            ...onemliGunler.map((gun) {
              return detayliOnemliGun(gun);
            }),
            const SizedBox(height: 5),
          ],
          if (liste.isNotEmpty) ...[
            const Text(
              'Görevler',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            ...liste.map((gorev) {
              return detayliGorev(gorev);
            }),
          ] else
            const Padding(
              padding: EdgeInsets.all(5),
              child: Text(
                'Bu gün için görev yok.',
                style: TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget takvimIzgarasi() {
    final bosluk = ay.weekday - 1;

    final gunSayisi =
        DateTime(ay.year, ay.month + 1, 0).day;

    final haftaSayisi =
    ((bosluk + gunSayisi) / 7).ceil();

    List<Widget> haftalar = [];

    for (int hafta = 0; hafta < haftaSayisi; hafta++) {
      List<Widget> gunler = [];
      bool seciliHafta = false;

      for (int sutun = 0; sutun < 7; sutun++) {
        final gun = hafta * 7 + sutun - bosluk + 1;

        gunler.add(gunKutusu(gun, gunSayisi));

        if (secili != null &&
            gun >= 1 &&
            gun <= gunSayisi &&
            secili!.day == gun) {
          seciliHafta = true;
        }
      }

      haftalar.add(Row(children: gunler));

      if (seciliHafta) {
        haftalar.add(genisleyenBolum());
      }
    }

    return Column(children: haftalar);
  }

  Widget takvimKarti() {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Column(
          children: [
            ayBasligi(),
            haftaBasliklari(),
            const SizedBox(height: 6),
            takvimIzgarasi(),
          ],
        ),
      ),
    );
  }

  Widget renkAciklamasi(String baslik, Color renk) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: renk,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          baslik,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (yukleniyor) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hata != null) {
      return Center(
        child: TextButton(
          onPressed: yukle,
          child: Text('$hata Tekrar dene'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      children: [
        Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Takvimim',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: buguneDon,
              icon: const Icon(
                Icons.today,
                size: 17,
              ),
              label: const Text('Bugün'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        takvimKarti(),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            renkAciklamasi(
              'Resmî Tatil',
              resmiTatilRengi,
            ),
            renkAciklamasi(
              'Dinî Bayram',
              diniBayramRengi,
            ),
            renkAciklamasi(
              'Önemli Gün',
              onemliGunRengi,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            renkAciklamasi(
              'Ödev',
              const Color(0xFF4F46E5),
            ),
            renkAciklamasi(
              'Proje',
              const Color(0xFF7C3AED),
            ),
            renkAciklamasi(
              'Sınav',
              const Color(0xFFDC2626),
            ),
            renkAciklamasi(
              'Quiz',
              const Color(0xFFD97706),
            ),
            renkAciklamasi(
              'Tamamlandı',
              const Color(0xFF059669),
            ),
          ],
        ),
        if (ay.year != 2026 && ay.year != 2027)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Bu yılın dinî bayram tarihleri '
                  'henüz tanımlanmamıştır.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ),
      ],
    );
  }
}
