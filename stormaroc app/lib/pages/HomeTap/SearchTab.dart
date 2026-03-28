import 'package:flutter/material.dart';
import 'package:stormaroc/database/database.dart';

class SearchTab extends StatefulWidget {
  @override
  _SearchTabState createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final TextEditingController searchController = TextEditingController();
  final Sqlbd db = Sqlbd();

  List<Map> allProduits = [];
  List<Map> filteredProduits = [];

  @override
  void initState() {
    super.initState();
    loadProduits();
  }

  void loadProduits() async {
    List<Map> produits = await db.getProduits();
    setState(() {
      allProduits = produits;
      filteredProduits = produits;
    });
  }

  void filterProduits(String query) {
    List<Map> results = allProduits.where((produit) {
      final title = produit['title'].toString().toLowerCase();
      return title.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredProduits = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0C2),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 3),
              TextField(
                controller: searchController,
                onChanged: filterProduits,
                decoration: InputDecoration(
                  hintText: 'Rechercher un produit',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (allProduits.isEmpty)
                const Center(
                  child: Text(
                    "Aucun produit disponible",
                  ),
                )
              else if (filteredProduits.isEmpty)
                const Center(
                  child: Text(
                    "Aucun résultat trouvé",
                  ),
                )
              else
                ...filteredProduits.map((produit) {
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    color: Colors.white,
                    child: ListTile(
                      title: Text(produit['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Stock : ${produit['stock']}"),
                          Text("Prix : ${produit['prix']} DH"),
                          Text("Total : ${produit['prixStock']} DH"),
                          Text("Catégorie : ${produit['category']}"),
                          Text("Date : ${produit['date']}"),
                        ],
                      ),
                    ),
                  );
                }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
