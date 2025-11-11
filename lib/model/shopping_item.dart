import 'package:floor/floor.dart';

@entity
class ShoppingItem {
  @primaryKey
  final int id;
  final String name;

  ShoppingItem(this.id, this.name);
}
