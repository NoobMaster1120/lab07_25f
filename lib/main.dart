import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'database/app_database.dart';
import 'model/shopping_item.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ 根据平台设置数据库工厂
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // ✅ 构建 Floor 数据库
  final database = await $FloorAppDatabase.databaseBuilder('shopping.db').build();

  runApp(MyApp(database: database));
}

class MyApp extends StatelessWidget {
  final AppDatabase database;
  const MyApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shopping List',
      home: ShoppingListPage(database: database),
    );
  }
}

class ShoppingListPage extends StatefulWidget {
  final AppDatabase database;
  const ShoppingListPage({super.key, required this.database});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final TextEditingController _controller = TextEditingController();
  List<ShoppingItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final dao = widget.database.shoppingDao;
    final allItems = await dao.getAllItems();
    setState(() => _items = allItems);
  }

  Future<void> _addItem(String name) async {
    if (name.isEmpty) return;
    final dao = widget.database.shoppingDao;
    final newItem = ShoppingItem(DateTime.now().millisecondsSinceEpoch, name);
    await dao.insertItem(newItem);
    await _loadItems();
    _controller.clear();
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    final dao = widget.database.shoppingDao;
    await dao.deleteItem(item);
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping List')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter item',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _addItem(_controller.text),
              child: const Text('Add'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (_, i) {
                  final item = _items[i];
                  return Card(
                    child: ListTile(
                      title: Text(item.name),
                      onLongPress: () => _deleteItem(item),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
