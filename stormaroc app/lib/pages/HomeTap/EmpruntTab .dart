import 'package:flutter/material.dart';
import 'package:stormaroc/database/database.dart';

class EmpruntTab extends StatefulWidget {
  const EmpruntTab({super.key});

  @override
  State<EmpruntTab> createState() => _EmpruntTabState();
}

class _EmpruntTabState extends State<EmpruntTab> {
  final Sqlbd db = Sqlbd();

  void refresh() => setState(() {});

  Future<void> deleteI3araById(int id) async {
    await db.deleteI3ara(id);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0C2),
      body: FutureBuilder<List<Map>>(
        future: db.getI3ara(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Erreur lors du chargement des emprunts"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun emprunt trouvé"));
          }

          List<Map> i3arat = snapshot.data!;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: i3arat.map((i3ara) {
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              FutureBuilder<String>(
                                future: db.getProduitTitle(i3ara['produitId']),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const Text("Chargement du titre...");
                                  } else if (snapshot.hasError) {
                                    return const Text("Erreur de chargement du titre");
                                  } else {
                                    return Text("Titre du produit : ${snapshot.data}",
                                        style: const TextStyle(fontWeight: FontWeight.bold));
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text("Confirmation de suppression"),
                                      content: const Text("Voulez-vous supprimer cet emprunt ?"),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx, false),
                                          child: const Text("Non"),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx, true),
                                          child: const Text("Oui"),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await deleteI3araById(i3ara['id']);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text("Nom de l'emprunteur : ${i3ara['userName']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("Numéro de téléphone : ${i3ara['userPhone']}"),
                          Text("Date de début : ${i3ara['dateDebut']}"),
                          Text("Date de fin : ${i3ara['dateFin']}"),
                          Text("Montant : ${i3ara['montant']} DH"),
                          Text("ID du produit : ${i3ara['produitId']}"),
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
}
