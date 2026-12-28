// Menu and cart demo (sample data, no server, no API keys).
// Setup: flutter create . --platforms=android,web
//        flutter pub get
//        flutter run
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

// ---------- Data ----------

class Dish {
  const Dish(this.name, this.category, this.price);
  final String name;
  final String category;
  final int price; // whole rupees, so totals have no rounding errors
}

const dishes = [
  Dish('Paneer Tikka', 'Starters', 180),
  Dish('Veg Spring Rolls', 'Starters', 140),
  Dish('Paneer Butter Masala', 'Main course', 240),
  Dish('Veg Biryani', 'Main course', 210),
  Dish('Butter Naan', 'Main course', 45),
  Dish('Masala Chaas', 'Drinks', 40),
  Dish('Cold Coffee', 'Drinks', 110),
  Dish('Gulab Jamun', 'Desserts', 80),
  Dish('Kulfi', 'Desserts', 90),
];

// ---------- Cart state ----------

class Cart extends ChangeNotifier {
  final Map<Dish, int> _items = {};

  Map<Dish, int> get items => Map.unmodifiable(_items);
  int get count => _items.values.fold(0, (sum, q) => sum + q);
  int get total =>
      _items.entries.fold(0, (sum, e) => sum + e.key.price * e.value);
  int quantityOf(Dish dish) => _items[dish] ?? 0;

  void add(Dish dish) {
    _items[dish] = quantityOf(dish) + 1;
    notifyListeners();
  }

  void decrease(Dish dish) {
    if (quantityOf(dish) <= 1) return; // use remove() to delete a dish
    _items[dish] = quantityOf(dish) - 1;
    notifyListeners();
  }

  void remove(Dish dish) {
    _items.remove(dish);
    notifyListeners();
  }
}

// ---------- App ----------

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final cart = Cart();

  @override
  void dispose() {
    cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Menu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E6B4F)),
      ),
      home: MenuScreen(cart: cart),
    );
  }
}

// ---------- Menu screen ----------

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.cart});
  final Cart cart;

  void _openCart(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CartScreen(cart: cart)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = dishes.map((d) => d.category).toSet();
    final headingStyle = Theme.of(context).textTheme.titleLarge;

    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Menu'),
          actions: [
            IconButton(
              tooltip: 'Open cart',
              onPressed: () => _openCart(context),
              icon: Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                child: const Icon(Icons.shopping_cart),
              ),
            ),
          ],
        ),
        body: ListView(
          children: [
            for (final category in categories) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: Text(category, style: headingStyle),
              ),
              for (final dish in dishes.where((d) => d.category == category))
                ListTile(
                  title: Text(dish.name),
                  subtitle: Text('₹${dish.price}'),
                  trailing: FilledButton.tonal(
                    onPressed: () => cart.add(dish),
                    child: Text(cart.quantityOf(dish) == 0
                        ? 'Add'
                        : 'Add (${cart.quantityOf(dish)})'),
                  ),
                ),
            ],
          ],
        ),
        bottomNavigationBar: cart.count == 0
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: FilledButton(
                    onPressed: () => _openCart(context),
                    child: Text('View cart: ₹${cart.total}'),
                  ),
                ),
              ),
      ),
    );
  }
}

// ---------- Cart screen ----------

class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart});
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Your cart')),
        body: cart.count == 0
            ? const Center(
                child: Text('Your cart is empty. Add a dish from the menu.'),
              )
            : ListView(
                children: [
                  for (final entry in cart.items.entries)
                    ListTile(
                      title: Text(entry.key.name),
                      subtitle: Text(
                          '₹${entry.key.price} × ${entry.value} = ₹${entry.key.price * entry.value}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Decrease quantity',
                            onPressed: entry.value > 1
                                ? () => cart.decrease(entry.key)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${entry.value}'),
                          IconButton(
                            tooltip: 'Increase quantity',
                            onPressed: () => cart.add(entry.key),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          IconButton(
                            tooltip: 'Remove dish',
                            onPressed: () => cart.remove(entry.key),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total: ₹${cart.total}',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ),
    );
  }
}

extension on CartScreen {
  get TextAlign => null;
}
