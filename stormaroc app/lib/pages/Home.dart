import 'package:flutter/material.dart';
import 'package:stormaroc/pages/HomeTap/EmpruntTab%20.dart';
import 'package:stormaroc/pages/HomeTap/SearchTab.dart';
import 'package:stormaroc/pages/HomeTap/StocksTab.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomepageState();
}

class _HomepageState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFF2C3E50),
          title: Text(
            "StorMaroc",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          bottom: TabBar(
            labelColor: Color(0xFFF5C06D),
            unselectedLabelColor: Colors.white,
            labelStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "Stocks"),
              Tab(text: "Recherche"),
              Tab(text: "Emprunts"),
            ],
          ),
        ),
        backgroundColor: Colors.white,
        body: TabBarView(children: [StocksTab(), SearchTab(), EmpruntTab()]),
      ),
    );
  }
}

























































