
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/ders.dart';
import '../models/gorev.dart';

class Veritabani {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await veritabaniOlustur();
    return _database!;
  }

  static Future<Database> veritabaniOlustur() async {
    String konum = join(
      await getDatabasesPath(),
      'uniflow.db',
    );

    return await openDatabase(
      konum,
      version: 2,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE Dersler (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ad TEXT NOT NULL,
            ogretmen TEXT NOT NULL,
            gun TEXT NOT NULL,
            baslangicSaati TEXT NOT NULL DEFAULT '',
            bitisSaati TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE Gorevler (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            dersId INTEGER NOT NULL,
            baslik TEXT NOT NULL,
            aciklama TEXT NOT NULL,
            tur TEXT NOT NULL,
            teslimTarihi TEXT NOT NULL,
            tamamlandi INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (dersId) REFERENCES Dersler(id)
            ON DELETE CASCADE
          )
        ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE Dersler ADD COLUMN "
                "baslangicSaati TEXT NOT NULL DEFAULT ''",
          );

          await db.execute(
            "ALTER TABLE Dersler ADD COLUMN "
                "bitisSaati TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  static Future<int> dersEkle(Ders ders) async {
    final db = await database;

    return await db.insert(
      'Dersler',
      ders.toMap(),
    );
  }

  static Future<List<Ders>> dersleriGetir() async {
    final db = await database;

    final kayitlar = await db.query('Dersler');

    return kayitlar.map((kayit) {
      return Ders.fromMap(kayit);
    }).toList();
  }

  static Future<int> dersGuncelle(Ders ders) async {
    final db = await database;

    return await db.update(
      'Dersler',
      ders.toMap(),
      where: 'id = ?',
      whereArgs: [ders.id],
    );
  }

  static Future<int> dersSil(int id) async {
    final db = await database;

    return await db.delete(
      'Dersler',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<List<Gorev>> gorevleriGetir() async {
    final db = await database;

    final kayitlar = await db.query(
      'Gorevler',
      orderBy: 'teslimTarihi ASC',
    );

    return kayitlar.map((kayit) {
      return Gorev.fromMap(kayit);
    }).toList();
  }

  static Future<int> gorevEkle(Gorev gorev) async {
    final db = await database;

    return await db.insert(
      'Gorevler',
      gorev.toMap(),
    );
  }

  static Future<int> gorevGuncelle(Gorev gorev) async {
    final db = await database;

    return await db.update(
      'Gorevler',
      gorev.toMap(),
      where: 'id = ?',
      whereArgs: [gorev.id],
    );
  }

  static Future<int> gorevSil(int id) async {
    final db = await database;

    return await db.delete(
      'Gorevler',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> gorevDurumu(
      int id,
      bool tamamlandi,
      ) async {
    final db = await database;

    int durum;

    if (tamamlandi == true) {
      durum = 1;
    } else {
      durum = 0;
    }

    return await db.update(
      'Gorevler',
      {'tamamlandi': durum},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
