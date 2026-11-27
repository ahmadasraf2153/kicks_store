import 'package:hive_ce/hive.dart';
import 'product_model.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 1)
class CartItemModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final ProductModel product;

  @HiveField(2)
  final int selectedSize;

  @HiveField(3)
  int quantity;

  CartItemModel({
    required this.id,
    required this.product,
    required this.selectedSize,
    this.quantity = 1,
  });

  int get subtotal => product.price * quantity;

  String get formattedSubtotal {
    final value = subtotal.toString();
    final result = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      result.write(value[i]);

      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }
}
