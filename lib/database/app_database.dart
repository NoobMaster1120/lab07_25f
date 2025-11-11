import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import '../model/shopping_item.dart';
import 'shopping_dao.dart';

part 'app_database.g.dart'; // will be generated automatically

@Database(version: 1, entities: [ShoppingItem])
abstract class AppDatabase extends FloorDatabase {
  ShoppingDao get shoppingDao;
}
