
import 'package:flutter/material.dart';
import '../database/veritabani.dart';
import 'package:flutter/services.dart';
import '../models/gorev.dart';
import '../widgets/ozet_karti.dart';
import 'dersler.dart';
import 'gorevler.dart';
import 'takvim.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() {
    return _AnaSayfaState();
  }
}

class _AnaSayfaState extends State<AnaSayfa> {
  int seciliIndex = 0;

  final List<Widget> sayfalar = [
    const GenelBakis(),
    const Dersler(),
    const Gorevler(),
    const Takvim(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),

        title: const Text(
          'UniFlow',
          style: TextStyle(
            color: Color(0xFF4F46E5),
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            tooltip: 'Uygulamadan çık',
            icon: const Icon(
              Icons.logout,
              color: Color(0xFF4F46E5),
            ),
            onPressed: () {
              SystemNavigator.pop();
            },
          ),
        ],
      ),
      body: sayfalar[seciliIndex],

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE8EAFB),
        selectedIndex: seciliIndex,

        onDestinationSelected: (index) {
          setState(() {
            seciliIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: 'Dersler',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt),
            label: 'Görevler',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Takvim',
          ),
        ],
      ),
    );
  }
}

class GenelBakis extends StatefulWidget {
  const GenelBakis({super.key});

  @override
  State<GenelBakis> createState() {
    return _GenelBakisState();
  }
}

class _GenelBakisState extends State<GenelBakis> {
  int dersSayisi = 0;
  int biten = 0;
  int bekleyen = 0;
  int geciken = 0;

  double oran = 0.0;

  bool yukleniyor = true;
  String? hata;

  List<Gorev> gorevler = [];
  List<Gorev> yaklasanGorevler = [];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    try {
      final dersKayitlari =
      await Veritabani.dersleriGetir();

      final gorevKayitlari =
      await Veritabani.gorevleriGetir();

      if (!mounted) {
        return;
      }

      setState(() {
        dersSayisi = dersKayitlari.length;
        gorevler = gorevKayitlari;

        istatistikHesapla();

        yukleniyor = false;
        hata = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          yukleniyor = false;
          hata = 'Veriler yüklenemedi.';
        });
      }
    }
  }

  void istatistikHesapla() {
    biten = 0;
    bekleyen = 0;
    geciken = 0;

    yaklasanGorevler = [];

    DateTime simdi = DateTime.now();

    DateTime bugun = DateTime(
      simdi.year,
      simdi.month,
      simdi.day,
    );

    for (final gorev in gorevler) {
      if (gorev.tamamlandi) {
        biten++;
      } else {
        bekleyen++;

        if (gorev.teslimTarihi.isBefore(bugun)) {
          geciken++;
        } else {
          yaklasanGorevler.add(gorev);
        }
      }
    }

    if (gorevler.isEmpty) {
      oran = 0.0;
    } else {
      oran = biten / gorevler.length;
    }

    yaklasanGorevler.sort((birinci, ikinci) {
      return birinci.teslimTarihi.compareTo(
        ikinci.teslimTarihi,
      );
    });

    yaklasanGorevler =
        yaklasanGorevler.take(3).toList();
  }

  Widget ozetKartlari() {
    return Row(
      children: [
        Expanded(
          child: OzetKarti(
            baslik: 'Dersler',
            sayi: '$dersSayisi',
            ikon: Icons.menu_book,
            renk: const Color(0xFF4F46E5),
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: OzetKarti(
            baslik: 'Bekleyen',
            sayi: '$bekleyen',
            ikon: Icons.access_time,
            renk: const Color(0xFFD97706),
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: OzetKarti(
            baslik: 'Biten',
            sayi: '$biten',
            ikon: Icons.check_circle_outline,
            renk: const Color(0xFF059669),
          ),
        ),
      ],
    );
  }

  Widget daireselGrafik() {
    int yuzde = (oran * 100).round();

    return SizedBox(
      width: 64,
      height: 64,

      child: Stack(
        alignment: Alignment.center,

        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: oran,
              strokeWidth: 7,
              color: const Color(0xFF4F46E5),
              backgroundColor: const Color(0xFFE8EAFB),
            ),
          ),

          Text(
            '%$yuzde',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4F46E5),
            ),
          ),
        ],
      ),
    );
  }

  Widget ilerlemeKarti() {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,

      child: Padding(
        padding: const EdgeInsets.all(12),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Akademik ilerleme',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                daireselGrafik(),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Text(
                        '${gorevler.length} toplam görev',
                        style: const TextStyle(
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        '$biten tamamlandı • $bekleyen bekliyor',
                        style: const TextStyle(
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        '$geciken geciken görev',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: oran,
              minHeight: 5,
              color: const Color(0xFF4F46E5),
              backgroundColor: const Color(0xFFE8EAFB),
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        ),
      ),
    );
  }

  Widget yaklasanGorevKarti(Gorev gorev) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 6),

      child: ListTile(
        dense: true,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 0,
        ),

        leading: Container(
          padding: const EdgeInsets.all(7),

          decoration: BoxDecoration(
            color: const Color(0xFFE8EAFB),
            borderRadius: BorderRadius.circular(10),
          ),

          child: const Icon(
            Icons.event_note,
            color: Color(0xFF4F46E5),
            size: 20,
          ),
        ),

        title: Text(
          gorev.baslik,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,

          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        subtitle: Text(
          '${gorev.tur} • ${tarihYaz(gorev.teslimTarihi)}',

          style: const TextStyle(
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget yaklasanGorevlerBolumu() {
    if (yaklasanGorevler.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),

        child: Text(
          'Yaklaşan görev bulunmuyor.',
        ),
      );
    }

    return Column(
      children: yaklasanGorevler.map((gorev) {
        return yaklasanGorevKarti(gorev);
      }).toList(),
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
      padding: const EdgeInsets.fromLTRB(
        12, 4, 12, 8,
      ),

      children: [
        ozetKartlari(),

        const SizedBox(height: 12),

        ilerlemeKarti(),

        const SizedBox(height: 14),

        const Text(
          'Yaklaşan görevler',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        yaklasanGorevlerBolumu(),
      ],
    );
  }
}
