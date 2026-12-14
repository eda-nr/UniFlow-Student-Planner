
import 'package:flutter/material.dart';
import '../models/gorev.dart';
import '../models/ders.dart';
import '../database/veritabani.dart';

String tarihYaz(DateTime tarih) {
  String gun = tarih.day.toString().padLeft(2, '0');
  String ay = tarih.month.toString().padLeft(2, '0');
  String yil = tarih.year.toString();

  return '$gun.$ay.$yil';
}

class Gorevler extends StatefulWidget {
  const Gorevler({super.key});

  @override
  State<Gorevler> createState() {
    return _GorevlerState();
  }
}

class _GorevlerState extends State<Gorevler> {
  List<Gorev> gorevler = [];
  List<Ders> dersler = [];

  int filtre = 0;
  bool yukleniyor = true;
  String? hata;

  final List<String> gorevTurleri = [
    'Ödev',
    'Proje',
    'Vize',
    'Final',
    'Quiz',
    'Bütünleme',
  ];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  // VERİ TABANINDAN KAYITLARI YÜKLEME
  Future<void> yukle() async {
    try {
      final dersKayitlari =
      await Veritabani.dersleriGetir();

      final gorevKayitlari =
      await Veritabani.gorevleriGetir();

      if (!mounted) return;

      setState(() {
        dersler = dersKayitlari;
        gorevler = gorevKayitlari;
        yukleniyor = false;
        hata = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          yukleniyor = false;
          hata = 'Kayıtlar yüklenemedi.';
        });
      }
    }
  }

  // DERS ADINI BULMA
  String dersAdi(int id) {
    for (final ders in dersler) {
      if (ders.id == id) {
        return ders.ad;
      }
    }

    return 'Ders bulunamadı';
  }

  // VERİ TABANI İŞLEMLERİ
  Future<void> islem(
      Future<int> Function() fonksiyon,
      ) async {
    try {
      await fonksiyon();
      await yukle();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'İşlem gerçekleştirilemedi.',
            ),
          ),
        );
      }
    }
  }

  // GÖREV TÜRÜNE GÖRE TARİH BAŞLIĞI
  String tarihBasligi(String tur) {
    if (tur == 'Ödev' || tur == 'Proje') {
      return 'Teslim tarihi';
    } else {
      return 'Sınav tarihi';
    }
  }

  // GÖREV RENKLERİ
  Color gorevRengi(String tur) {
    switch (tur) {
      case 'Ödev':
        return const Color(0xFFE8EAFB);

      case 'Proje':
        return const Color(0xFFDBEAFE);

      case 'Vize':
        return const Color(0xFFFEF3C7);

      case 'Final':
        return const Color(0xFFFEE2E2);

      case 'Quiz':
        return const Color(0xFFF3E8FF);

      case 'Bütünleme':
        return const Color(0xFFCCFBF1);

      default:
        return Colors.grey.shade200;
    }
  }

  // GÖREV SİMGELERİ
  IconData gorevSimgesi(String tur) {
    switch (tur) {
      case 'Ödev':
        return Icons.assignment;

      case 'Proje':
        return Icons.folder;

      case 'Vize':
      case 'Final':
        return Icons.edit_note;

      case 'Quiz':
        return Icons.quiz;

      case 'Bütünleme':
        return Icons.menu_book;

      default:
        return Icons.event;
    }
  }

  // KALAN GÜNÜ HESAPLAMA
  String kalanGun(DateTime tarih) {
    DateTime simdi = DateTime.now();

    DateTime bugun = DateTime.utc(
      simdi.year,
      simdi.month,
      simdi.day,
    );

    DateTime hedef = DateTime.utc(
      tarih.year,
      tarih.month,
      tarih.day,
    );

    int gun = hedef.difference(bugun).inDays;

    if (gun < 0) {
      return 'Tarihi geçti';
    } else if (gun == 0) {
      return 'Bugün';
    } else if (gun == 1) {
      return 'Yarın';
    } else {
      return '$gun gün kaldı';
    }
  }

  // GÖREV EKLEME VE DÜZENLEME FORMU
  Future<void> form([Gorev? eski]) async {
    if (dersler.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Önce Dersler bölümünden bir ders ekle.',
          ),
        ),
      );

      return;
    }

    String baslik = eski?.baslik ?? '';
    String aciklama = eski?.aciklama ?? '';
    String tur = eski?.tur ?? 'Ödev';

    int dersId =
        eski?.dersId ?? dersler.first.id!;

    DateTime tarih =
        eski?.teslimTarihi ?? DateTime.now();

    final anahtar = GlobalKey<FormState>();

    final sonuc = await showDialog<Gorev>(
      context: context,

      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, yenile) {
            return AlertDialog(
              title: Text(
                eski == null
                    ? 'Yeni Görev'
                    : 'Görevi Düzenle',
              ),

              content: SingleChildScrollView(
                child: Form(
                  key: anahtar,

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      TextFormField(
                        initialValue: baslik,

                        decoration:
                        const InputDecoration(
                          labelText: 'Görev başlığı',
                        ),

                        validator: (deger) {
                          if (deger == null ||
                              deger.trim().isEmpty) {
                            return 'Başlık gerekli';
                          }

                          return null;
                        },

                        onChanged: (deger) {
                          baslik = deger;
                        },
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        initialValue: aciklama,
                        maxLines: 2,

                        decoration:
                        const InputDecoration(
                          labelText: 'Açıklama',
                        ),

                        onChanged: (deger) {
                          aciklama = deger;
                        },
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<int>(
                        initialValue: dersId,
                        isExpanded: true,

                        decoration:
                        const InputDecoration(
                          labelText: 'İlgili ders',
                        ),

                        items: dersler.map((ders) {
                          return DropdownMenuItem<int>(
                            value: ders.id!,

                            child: Text(
                              ders.ad,
                              overflow:
                              TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),

                        onChanged: (deger) {
                          if (deger != null) {
                            yenile(() {
                              dersId = deger;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 10),

                      DropdownButtonFormField<String>(
                        initialValue: tur,

                        decoration:
                        const InputDecoration(
                          labelText: 'Görev türü',
                        ),

                        items: gorevTurleri.map((turAdi) {
                          return DropdownMenuItem<String>(
                            value: turAdi,
                            child: Text(turAdi),
                          );
                        }).toList(),

                        onChanged: (deger) {
                          if (deger != null) {
                            yenile(() {
                              tur = deger;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 12),

                      OutlinedButton.icon(
                        icon: const Icon(
                          Icons.calendar_today,
                        ),

                        label: Text(
                          '${tarihBasligi(tur)}: '
                              '${tarihYaz(tarih)}',
                        ),

                        onPressed: () async {
                          final secim =
                          await showDatePicker(
                            context: ctx,
                            initialDate: tarih,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );

                          if (secim != null &&
                              ctx.mounted) {
                            yenile(() {
                              tarih = secim;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                  },

                  child: const Text('İptal'),
                ),

                FilledButton(
                  onPressed: () {
                    if (!anahtar.currentState!
                        .validate()) {
                      return;
                    }

                    final yeniGorev = Gorev(
                      id: eski?.id,
                      dersId: dersId,
                      baslik: baslik.trim(),
                      aciklama: aciklama.trim(),
                      tur: tur,

                      teslimTarihi: DateTime(
                        tarih.year,
                        tarih.month,
                        tarih.day,
                      ),

                      tamamlandi:
                      eski?.tamamlandi ?? false,
                    );

                    Navigator.pop(ctx, yeniGorev);
                  },

                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || sonuc == null) {
      return;
    }

    if (eski == null) {
      await islem(() {
        return Veritabani.gorevEkle(sonuc);
      });
    } else {
      await islem(() {
        return Veritabani.gorevGuncelle(sonuc);
      });
    }
  }

  // GÖREV SİLME
  Future<void> sil(Gorev gorev) async {
    final onay = await showDialog<bool>(
      context: context,

      builder: (ctx) {
        return AlertDialog(
          title: const Text('Görevi sil'),

          content: Text(
            '${gorev.baslik} silinsin mi?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx, false);
              },

              child: const Text('İptal'),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(ctx, true);
              },

              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (mounted && onay == true) {
      await islem(() {
        return Veritabani.gorevSil(gorev.id!);
      });
    }
  }

  // GÖREV AÇIKLAMASINI GÖSTERME
  void aciklamaGoster(Gorev gorev) {
    showDialog<void>(
      context: context,

      builder: (ctx) {
        return AlertDialog(
          title: Text(gorev.baslik),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  dersAdi(gorev.dersId),

                  style: const TextStyle(
                    color: Color(0xFF4F46E5),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Görev türü: ${gorev.tur}',
                ),

                Text(
                  '${tarihBasligi(gorev.tur)}: '
                      '${tarihYaz(gorev.teslimTarihi)}',
                ),

                Text(
                  gorev.tamamlandi
                      ? 'Durum: Tamamlandı'
                      : 'Durum: Bekliyor',
                ),

                const Divider(height: 24),

                const Text(
                  'Açıklama',

                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  gorev.aciklama.isEmpty
                      ? 'Açıklama bulunmuyor.'
                      : gorev.aciklama,
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },

              child: const Text('Kapat'),
            ),
          ],
        );
      },
    );
  }

  // GÖREVLERİ FİLTRELEME
  List<Gorev> filtrelenmisGorevler() {
    List<Gorev> liste = [];

    if (filtre == 0) {
      liste = gorevler;
    } else if (filtre == 1) {
      liste = gorevler.where((gorev) {
        return !gorev.tamamlandi;
      }).toList();
    } else if (filtre == 2) {
      liste = gorevler.where((gorev) {
        return gorev.tamamlandi;
      }).toList();
    }

    return liste;
  }

  // KOMPAKT GÖREV KARTI
  Widget gorevKarti(Gorev gorev) {
    return Card(
      color: Colors.white,
      elevation: 0,

      margin: const EdgeInsets.only(
        bottom: 7,
      ),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),

        side: const BorderSide(
          color: Color(0xFFE2E8F0),
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          2, 8, 2, 8,
        ),

        child: Row(
          crossAxisAlignment:
          CrossAxisAlignment.center,

          children: [
            Checkbox(
              value: gorev.tamamlandi,

              activeColor:
              const Color(0xFF4F46E5),

              onChanged: (deger) {
                if (deger != null) {
                  islem(() {
                    return Veritabani.gorevDurumu(
                      gorev.id!,
                      deger,
                    );
                  });
                }
              },
            ),

            Expanded(
              child: InkWell(
                onTap: () {
                  aciklamaGoster(gorev);
                },

                borderRadius:
                BorderRadius.circular(8),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      gorev.baslik,

                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,

                        decoration: gorev.tamamlandi
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      dersAdi(gorev.dersId),

                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Wrap(
                      spacing: 6,
                      runSpacing: 4,

                      crossAxisAlignment:
                      WrapCrossAlignment.center,

                      children: [
                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),

                          decoration: BoxDecoration(
                            color: gorevRengi(
                              gorev.tur,
                            ),

                            borderRadius:
                            BorderRadius.circular(5),
                          ),

                          child: Row(
                            mainAxisSize:
                            MainAxisSize.min,

                            children: [
                              Icon(
                                gorevSimgesi(gorev.tur),
                                size: 12,
                              ),

                              const SizedBox(width: 3),

                              Text(
                                gorev.tur,

                                style: const TextStyle(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Text(
                          tarihYaz(
                            gorev.teslimTarihi,
                          ),

                          style: const TextStyle(
                            fontSize: 11,
                          ),
                        ),

                        Text(
                          gorev.tamamlandi
                              ? 'Tamamlandı'
                              : kalanGun(
                            gorev.teslimTarihi,
                          ),

                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,

                            color: gorev.tamamlandi
                                ? const Color(0xFF059669)
                                : const Color(0xFF4F46E5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),

              onSelected: (deger) {
                if (deger == 'edit') {
                  form(gorev);
                } else if (deger == 'delete') {
                  sil(gorev);
                } else if (deger == 'detail') {
                  aciklamaGoster(gorev);
                }
              },

              itemBuilder: (context) {
                return const [
                  PopupMenuItem(
                    value: 'detail',

                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Color(0xFF4F46E5),
                        ),

                        SizedBox(width: 8),

                        Text('Ayrıntıları Gör'),
                      ],
                    ),
                  ),

                  PopupMenuItem(
                    value: 'edit',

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
                    value: 'delete',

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
                ];
              },
            ),
          ],
        ),
      ),
    );
  }

  // GÖREV LİSTESİ
  Widget gorevListesi(List<Gorev> liste) {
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

    if (liste.isEmpty) {
      return const Center(
        child: Text(
          'Bu bölümde henüz görev yok.',
        ),
      );
    }

    return ListView.builder(
      itemCount: liste.length,

      itemBuilder: (context, index) {
        final gorev = liste[index];

        return gorevKarti(gorev);
      },
    );
  }

  // GÖREVLER EKRANI
  @override
  Widget build(BuildContext context) {
    final liste = filtrelenmisGorevler();

    final filtreAdlari = [
      'Tümü',
      'Bekleyen',
      'Biten',
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        12, 4, 12, 8,
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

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
                    'Görevlerim',

                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '${liste.length} görev',

                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              FloatingActionButton.small(
                heroTag: 'gorevEkle',

                onPressed: () {
                  form();
                },

                backgroundColor:
                const Color(0xFF4F46E5),

                foregroundColor: Colors.white,

                child: const Icon(Icons.add),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Wrap(
            spacing: 6,

            children: List.generate(3, (index) {
              return ChoiceChip(
                label: Text(
                  filtreAdlari[index],

                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),

                selected: filtre == index,

                visualDensity:
                VisualDensity.compact,

                onSelected: (deger) {
                  setState(() {
                    filtre = index;
                  });
                },
              );
            }),
          ),

          const SizedBox(height: 6),

          Expanded(
            child: gorevListesi(liste),
          ),
        ],
      ),
    );
  }
}
