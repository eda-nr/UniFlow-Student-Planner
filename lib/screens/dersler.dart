
import 'package:flutter/material.dart';
import '../models/ders.dart';
import '../database/veritabani.dart';

class Dersler extends StatefulWidget {
  const Dersler({super.key});

  @override
  State<Dersler> createState() => _DerslerState();
}

class _DerslerState extends State<Dersler> {
  List<Ders> dersListesi = [];

  final List<String> gunler = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  @override
  void initState() {
    super.initState();
    dersleriYukle();
  }

  // VERİ TABANINDAN DERSLERİ YÜKLEME
  Future<void> dersleriYukle() async {
    final dersler = await Veritabani.dersleriGetir();

    dersler.sort((a, b) {
      int gunSirasi = gunler.indexOf(a.gun).compareTo(
        gunler.indexOf(b.gun),
      );

      if (gunSirasi != 0) {
        return gunSirasi;
      }

      return a.baslangicSaati.compareTo(
        b.baslangicSaati,
      );
    });

    if (!mounted) return;

    setState(() {
      dersListesi = dersler;
    });
  }

  // SAATİ 24 SAATLİK FORMATA ÇEVİRME
  String saatYaz(TimeOfDay saat) {
    String saatDegeri =
    saat.hour.toString().padLeft(2, '0');

    String dakikaDegeri =
    saat.minute.toString().padLeft(2, '0');

    return '$saatDegeri:$dakikaDegeri';
  }

  // KAYITLI SAATİ OKUMA
  TimeOfDay saatOku(String saat) {
    if (saat.isEmpty) {
      return const TimeOfDay(hour: 9, minute: 0);
    }

    final parcalar = saat.split(':');

    return TimeOfDay(
      hour: int.parse(parcalar[0]),
      minute: int.parse(parcalar[1]),
    );
  }

  // SAAT SEÇME PENCERESİ
  Future<TimeOfDay?> saatSec(
      BuildContext context,
      String mevcutSaat,
      ) async {
    return await showTimePicker(
      context: context,
      initialTime: saatOku(mevcutSaat),

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        );
      },
    );
  }

  // DERS EKLEME VE DÜZENLEME FORMU
  Future<void> dersFormu([Ders? eskiDers]) async {
    String ad = eskiDers?.ad ?? '';
    String ogretmen = eskiDers?.ogretmen ?? '';
    String seciliGun = eskiDers?.gun ?? 'Pazartesi';

    String baslangicSaati =
        eskiDers?.baslangicSaati ?? '';

    String bitisSaati =
        eskiDers?.bitisSaati ?? '';

    String? hata;

    final sonuc = await showDialog<Ders>(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: Text(
                eskiDers == null
                    ? 'Yeni Ders Ekle'
                    : 'Dersi Düzenle',
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.stretch,

                  children: [
                    TextFormField(
                      initialValue: ad,

                      decoration: const InputDecoration(
                        labelText: 'Ders adı',
                      ),

                      onChanged: (deger) {
                        ad = deger;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      initialValue: ogretmen,

                      decoration: const InputDecoration(
                        labelText: 'Öğretim elemanı',
                      ),

                      onChanged: (deger) {
                        ogretmen = deger;
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: seciliGun,
                      isExpanded: true,

                      decoration: const InputDecoration(
                        labelText: 'Ders günü',
                      ),

                      items: gunler.map((gun) {
                        return DropdownMenuItem(
                          value: gun,
                          child: Text(gun),
                        );
                      }).toList(),

                      onChanged: (deger) {
                        dialogSetState(() {
                          seciliGun = deger!;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Ders saatleri',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),

                      label: Text(
                        baslangicSaati.isEmpty
                            ? 'Başlangıç saati'
                            : 'Başlangıç: $baslangicSaati',
                      ),

                      onPressed: () async {
                        final secilen = await saatSec(
                          context,
                          baslangicSaati,
                        );

                        if (secilen != null &&
                            context.mounted) {
                          dialogSetState(() {
                            baslangicSaati =
                                saatYaz(secilen);
                            hata = null;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 6),

                    OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),

                      label: Text(
                        bitisSaati.isEmpty
                            ? 'Bitiş saati'
                            : 'Bitiş: $bitisSaati',
                      ),

                      onPressed: () async {
                        final secilen = await saatSec(
                          context,
                          bitisSaati,
                        );

                        if (secilen != null &&
                            context.mounted) {
                          dialogSetState(() {
                            bitisSaati = saatYaz(secilen);
                            hata = null;
                          });
                        }
                      },
                    ),

                    if (hata != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                        ),

                        child: Text(
                          hata!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },

                  child: const Text('İptal'),
                ),

                ElevatedButton(
                  onPressed: () {
                    if (ad.trim().isEmpty ||
                        ogretmen.trim().isEmpty) {
                      dialogSetState(() {
                        hata = 'Lütfen tüm alanları doldurun.';
                      });

                      return;
                    }

                    if (baslangicSaati.isEmpty ||
                        bitisSaati.isEmpty) {
                      dialogSetState(() {
                        hata = 'Lütfen ders saatlerini seçin.';
                      });

                      return;
                    }

                    if (bitisSaati.compareTo(
                      baslangicSaati,
                    ) <=
                        0) {
                      dialogSetState(() {
                        hata =
                        'Bitiş saati başlangıç saatinden '
                            'sonra olmalıdır.';
                      });

                      return;
                    }

                    Navigator.pop(
                      dialogContext,

                      Ders(
                        id: eskiDers?.id,
                        ad: ad.trim(),
                        ogretmen: ogretmen.trim(),
                        gun: seciliGun,
                        baslangicSaati: baslangicSaati,
                        bitisSaati: bitisSaati,
                      ),
                    );
                  },

                  child: Text(
                    eskiDers == null
                        ? 'Kaydet'
                        : 'Güncelle',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || sonuc == null) return;

    if (eskiDers == null) {
      await Veritabani.dersEkle(sonuc);
    } else {
      await Veritabani.dersGuncelle(sonuc);
    }

    await dersleriYukle();
  }

  // DERS SİLME
  Future<void> dersSil(Ders ders) async {
    final onay = await showDialog<bool>(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Dersi Sil'),

          content: Text(
            '${ders.ad} dersini silmek istediğine emin misin? '
                'Bu derse bağlı görevler de silinecektir.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('İptal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (!mounted || onay != true) return;

    await Veritabani.dersSil(ders.id!);
    await dersleriYukle();
  }

  // DERS KARTI TASARIMI
  Widget dersKarti(Ders ders) {
    String saatBilgisi =
    ders.baslangicSaati.isEmpty ||
        ders.bitisSaati.isEmpty
        ? 'Saat belirlenmedi'
        : '${ders.baslangicSaati} - ${ders.bitisSaati}';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 7),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),

        side: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          10, 8, 4, 8,
        ),

        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),

              decoration: BoxDecoration(
                color: const Color(0xFFE8EAFB),
                borderRadius: BorderRadius.circular(10),
              ),

              child: const Icon(
                Icons.menu_book,
                color: Color(0xFF4F46E5),
                size: 21,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Text(
                    ders.ad,

                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    ders.ogretmen,

                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Wrap(
                    spacing: 8,
                    runSpacing: 3,

                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: Color(0xFF4F46E5),
                          ),

                          const SizedBox(width: 4),

                          Text(
                            ders.gun,

                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF4F46E5),
                            ),
                          ),
                        ],
                      ),

                      Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 12,
                            color: Color(0xFF4F46E5),
                          ),

                          const SizedBox(width: 4),

                          Text(
                            saatBilgisi,

                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF4F46E5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),

              onSelected: (secim) {
                if (secim == 'duzenle') {
                  dersFormu(ders);
                } else if (secim == 'sil') {
                  dersSil(ders);
                }
              },

              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'duzenle',

                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        color: Color(0xFF4F46E5),
                      ),

                      SizedBox(width: 8),

                      Text('Düzenle'),
                    ],
                  ),
                ),

                PopupMenuItem(
                  value: 'sil',

                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),

                      SizedBox(width: 8),

                      Text('Sil'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // EKRAN TASARIMI
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        12, 4, 12, 8,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

            children: [
              Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Derslerim',

                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '${dersListesi.length} kayıtlı ders',

                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              FloatingActionButton.small(
                heroTag: 'dersEkle',
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,

                onPressed: () {
                  dersFormu();
                },

                child: const Icon(Icons.add),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Expanded(
            child: dersListesi.isEmpty
                ? const Center(
              child: Text(
                'Henüz ders eklenmedi.',
              ),
            )
                : ListView.builder(
              itemCount: dersListesi.length,

              itemBuilder: (context, index) {
                return dersKarti(
                  dersListesi[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
