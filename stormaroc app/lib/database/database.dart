import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Sqlbd {
  static Database? _db;

  Future<Database?> get db async {
    if (_db == null) {
      _db = await _initDb();
      return _db;
    } else {
      return _db;
    }
  }

  Future<Database> _initDb() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, "Produit.db");

    Database mydb = await openDatabase(path, version: 1, onCreate: _onCreate);
    return mydb;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
  CREATE TABLE admin (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    phone TEXT NOT NULL,
    password TEXT NOT NULL
  )
''');

    await db.execute('''
  CREATE TABLE produit (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    stock INTEGER,
    prix DOUBLE,
    prixStock DOUBLE,
    date TEXT,
    category TEXT
  )
''');

    await db.execute('''
  CREATE TABLE i3ara (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    produitId INTEGER NOT NULL,
    userName TEXT NOT NULL,
    userPhone TEXT NOT NULL,
    dateDebut TEXT NOT NULL,
    dateFin TEXT NOT NULL,
    montant DOUBLE NOT NULL,
    FOREIGN KEY(produitId) REFERENCES produit(id)
  )
''');
  }

  Future<int> insertI3ara({
    required int produitId,
    required String userName,
    required String userPhone,
    required String dateDebut,
    required String dateFin,
    required double montant,
  }) async {
    Database? mydb = await db;
    return await mydb!.insert("i3ara", {
      "produitId": produitId,
      "userName": userName,
      "userPhone": userPhone,
      "dateDebut": dateDebut,
      "dateFin": dateFin,
      "montant": montant,
    });
  }

  Future<List<Map<String, dynamic>>> getProduitById(int produitId) async {
    final database = await db;
    return await database!.query(
      'produit',
      where: 'id = ?',
      whereArgs: [produitId],
    );
  }

  Future<String> getProduitTitle(int produitId) async {
    List<Map<String, dynamic>> produits = await getProduitById(produitId);
    if (produits.isNotEmpty) {
      return produits.first['title'];
    }
    return "null";
  }

  Future<List<Map>> getI3ara() async {
    Database? mydb = await db;
    return await mydb!.query("i3ara");
  }

  Future<int> deleteI3ara(int id) async {
    Database? mydb = await db;
    return await mydb!.delete("i3ara", where: "id = ${id}");
  }

  Future<int> insertAdmin(String phone, String password) async {
    Database? mydb = await db;
    return await mydb!.insert("admin", {"phone": phone, "password": password});
  }

  Future<List<Map>> getProduits() async {
    Database? mydb = await db;
    return await mydb!.query("produit");
  }

  Future<int> insertProduit(
    String title,
    int stock,
    double prix,
    String category,
    String date,
  ) async {
    Database? mydb = await db;
    return await mydb!.insert("produit", {
      "title": title,
      "stock": stock,
      "category": category,
      "date": date,
      "prix": prix,
      "prixStock": stock * prix,
    });
  }

  Future<int> updateProduit(
    int id,
    String title,
    int stock,
    double prix,
    String category,
  ) async {
    Database? mydb = await db;
    return await mydb!.update("produit", {
      "title": title,
      "stock": stock,
      "prix": prix,
      "prixStock": stock * prix,
      "category": category,
    }, where: "id = ${id}");
  }

  Future<int> deleteProduit(int id) async {
    Database? mydb = await db;
    return await mydb!.delete("produit", where: "id = ${id}");
  }

  Future<int> addStock(int id) async {
    Database? mydb = await db;

    List<Map<String, dynamic>> result = await mydb!.query(
      'produit',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return 0;

    int oldStock = result[0]['stock'];
    double prix = result[0]['prix'];
    int newStock = oldStock + 1;
    double newPrixStock = newStock * prix;

    // UPDATE
    return await mydb.update(
      'produit',
      {'stock': newStock, 'prixStock': newPrixStock},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> MoinsStock(int id) async {
    Database? mydb = await db;

    List<Map<String, dynamic>> result = await mydb!.query(
      'produit',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return 0;

    int oldStock = result[0]['stock'];
    double prix = result[0]['prix'];
    int newStock = oldStock - 1;
    double newPrixStock = newStock * prix;

    // UPDATE
    return await mydb.update(
      'produit',
      {'stock': newStock, 'prixStock': newPrixStock},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}








































