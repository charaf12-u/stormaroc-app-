import 'package:flutter/material.dart';
import 'package:stormaroc/database/database.dart';

class StocksTab extends StatefulWidget {
  const StocksTab({super.key});

  @override
  State<StocksTab> createState() => _StocksTabState();
}

class _StocksTabState extends State<StocksTab> {
  final Sqlbd db = Sqlbd();

  void refresh() => setState(() {});

  Widget buildIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0C2),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        backgroundColor: const Color(0xFF2C3E50),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<Map>>(
        future: db.getProduits(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Erreur lors du chargement des produits"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun produit disponible"));
          }

          List<Map> produits = snapshot.data!;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: produits.map((produit) {
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(produit['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text("Stock : ${produit['stock']}"),
                                Text("Prix : ${produit['prix']} DH"),
                                Text("Total : ${produit['prixStock']} DH"),
                                Text("Catégorie : ${produit['category']}"),
                                Text("Date : ${produit['date']}"),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              buildIconButton(
                                icon: Icons.add,
                                color: Colors.green,
                                onPressed: () async {
                                  await db.addStock(produit['id']);
                                  refresh();
                                },
                              ),
                              buildIconButton(
                                icon: Icons.remove,
                                color: Colors.orange,
                                onPressed: () async {
                                  await db.MoinsStock(produit['id']);
                                  refresh();
                                },
                              ),
                              buildIconButton(
                                icon: Icons.edit,
                                color: Colors.blue,
                                onPressed: () {
                                  showEditDialog(produit);
                                },
                              ),
                              buildIconButton(
                                icon: Icons.delete,
                                color: Colors.red,
                                onPressed: () async {
                                  await db.deleteProduit(produit['id']);
                                  refresh();
                                },
                              ),
                              buildIconButton(
                                icon: Icons.add_business,
                                color: Colors.purple,
                                onPressed: () {
                                  showAddI3araDialog(produit['id']);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  void showAddI3araDialog(int produitId) {
    final userNameController = TextEditingController();
    final userPhoneController = TextEditingController();
    final dateDebutController = TextEditingController();
    final dateFinController = TextEditingController();
    final montantController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ajouter une location"),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: userNameController,
                  decoration: const InputDecoration(labelText: "Nom du locataire"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: userPhoneController,
                  decoration: const InputDecoration(labelText: "Numéro de téléphone"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: dateDebutController,
                  decoration: const InputDecoration(labelText: "Date de début"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: dateFinController,
                  decoration: const InputDecoration(labelText: "Date de fin"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: montantController,
                  decoration: const InputDecoration(labelText: "Montant"),
                  keyboardType: TextInputType.number,
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Confirmer"),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                await db.insertI3ara(
                  produitId: produitId,
                  userName: userNameController.text,
                  userPhone: userPhoneController.text,
                  dateDebut: dateDebutController.text,
                  dateFin: dateFinController.text,
                  montant: double.parse(montantController.text),
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Données de location enregistrées avec succès")),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void showEditDialog(Map produit) {
    final titleController = TextEditingController(text: produit['title']);
    final prixController = TextEditingController(text: produit['prix'].toString());
    final stockController = TextEditingController(text: produit['stock'].toString());
    final categoryController = TextEditingController(text: produit['category']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Modifier le produit"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: "Titre")),
              TextField(controller: prixController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Prix")),
              TextField(controller: stockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Stock")),
              TextField(controller: categoryController, decoration: const InputDecoration(labelText: "Catégorie")),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Enregistrer"),
            onPressed: () async {
              await db.updateProduit(
                produit['id'],
                titleController.text,
                int.parse(stockController.text),
                double.parse(prixController.text),
                categoryController.text,
              );
              Navigator.pop(context);
              refresh();
            },
          ),
        ],
      ),
    );
  }

  void showAddDialog() {
    final titleController = TextEditingController();
    final prixController = TextEditingController();
    final stockController = TextEditingController();
    final categoryController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ajouter un nouveau produit"),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Titre"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: prixController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Prix"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Stock"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
                TextFormField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: "Catégorie"),
                  validator: (val) => val == null || val.isEmpty ? "Champ requis" : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Ajouter"),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                String nowDate = DateTime.now().toIso8601String().split('T').first;
                await db.insertProduit(
                  titleController.text,
                  int.parse(stockController.text),
                  double.parse(prixController.text),
                  categoryController.text,
                  nowDate,
                );
                Navigator.pop(context);
                refresh();
              }
            },
          ),
        ],
      ),
    );
  }
}
