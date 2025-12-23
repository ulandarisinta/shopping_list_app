import 'dart:convert';   // Hilangkan spasi setelah 'dart:'
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shopping_item.dart';  // Pastikan path ini benar dan file ada

class ShoppingListScreen extends StatefulWidget {
  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ShoppingItem> items = [];

  final nameController = TextEditingController();
  final qtyController = TextEditingController();

  String selectedCategory = 'Makanan';
  final List<String> categories = [
    'Makanan',
    'Minuman',
    'Elektronik',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    super.dispose();
  }

  // Simpan data ke SharedPreferences
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonData = items.map((e) => e.toJson()).toList();
    await prefs.setString('shopping_items', jsonEncode(jsonData));
  }

  // Load data dari SharedPreferences
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('shopping_items');
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      setState(() {
        items = decoded.map((e) => ShoppingItem.fromJson(e)).toList();
      });
    }
  }

  // Menambah item shopping list
  void addItem() {
    if (nameController.text.isEmpty || qtyController.text.isEmpty) return;

    final qty = int.tryParse(qtyController.text);
    if (qty == null) return;

    setState(() {
      items.add(
        ShoppingItem(
          name: nameController.text,
          quantity: qty,
          category: selectedCategory,
        ),
      );
    });

    saveData();
    nameController.clear();
    qtyController.clear();
  }

  // Menghapus item shopping list berdasarkan index
  void deleteItem(int index) {
    setState(() {
      items.removeAt(index);
    });
    saveData();
  }

  int get boughtCount => items.where((e) => e.isBought).length;
  int get notBoughtCount => items.where((e) => !e.isBought).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping List App')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Item',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: categories
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedCategory = value!);
                  },
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: addItem,
                  child: const Text('Tambah Item'),
                ),
              ],
            ),
          ),
          Text(
            'Sudah Dibeli: $boughtCount | Belum Dibeli: $notBoughtCount',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    title: Text(
                      '${item.name} (${item.quantity})',
                      style: TextStyle(
                        decoration: item.isBought
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(item.category),
                    leading: Checkbox(
                      value: item.isBought,
                      onChanged: (value) {
                        setState(() {
                          item.isBought = value!;
                        });
                        saveData();
                      },
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteItem(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}