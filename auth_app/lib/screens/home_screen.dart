import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List categories = [];
  List products = [];

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
  }

  Future<void> fetchCategories() async {
    final res =
        await http.get(Uri.parse("https://dummyjson.com/products/categories"));

    setState(() {
      categories = jsonDecode(res.body);
    });
  }

  Future<void> fetchProducts() async {
    final res = await http.get(Uri.parse("https://dummyjson.com/products"));

    setState(() {
      products = jsonDecode(res.body)['products'];
    });
  }

  Future<void> fetchByCategory(String cat) async {
    final res = await http
        .get(Uri.parse("https://dummyjson.com/products/category/$cat"));

    setState(() {
      products = jsonDecode(res.body)['products'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: categories.length + 1,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Products"),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: "All"),
              ...categories.map((e) => Tab(text: e.toString())).toList(),
            ],
            onTap: (index) {
              if (index == 0) {
                fetchProducts();
              } else {
                fetchByCategory(categories[index - 1]);
              }
            },
          ),
        ),
        drawer: Drawer(
          child: ListView(
            children: [
              DrawerHeader(child: Text("Menu")),
              ListTile(title: Text("Profile")),
              ListTile(title: Text("Settings")),
              ListTile(
                title: Text("Logout"),
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                  );
                },
              ),
            ],
          ),
        ),
        body: GridView.builder(
          padding: EdgeInsets.all(10),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 0.7),
          itemBuilder: (context, index) {
            var p = products[index];

            return Card(
              child: Column(
                children: [
                  Image.network(p['thumbnail'], height: 100),
                  Text(p['title']),
                  Text("\$${p['price']}"),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
