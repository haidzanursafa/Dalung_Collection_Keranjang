import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class Product {
  final int id;
  final String name;
  final double price;
  final String subtitle;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.subtitle,
    required this.icon,
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final List<Product> _catalog = const [
    Product(id: 1, name: 'Jaket Hitam', price: 200000, subtitle: 'Material tebal & stylish', icon: Icons.checkroom),
    Product(id: 2, name: 'Kaos Putih', price: 80000, subtitle: 'Katun lembut premium', icon: Icons.checkroom),
    Product(id: 3, name: 'Kemeja Denim', price: 150000, subtitle: 'Casual & rapi', icon: Icons.checkroom),
    Product(id: 4, name: 'Hoodie Merah', price: 180000, subtitle: 'Hangat & nyaman', icon: Icons.checkroom),
    Product(id: 5, name: 'Celana Jeans', price: 220000, subtitle: 'Potongan modern', icon: Icons.checkroom),
  ];

  final Set<int> _cart = {};

  void _toggleItem(int id) {
    setState(() {
      if (_cart.contains(id)) {
        _cart.remove(id);
      } else {
        _cart.add(id);
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dalung Collection - Flutter 3',
      theme: ThemeData(primarySwatch: Colors.grey),
      routes: {
        '/': (context) => CatalogPage(catalog: _catalog, cart: _cart, onToggleItem: _toggleItem),
        '/checkout': (context) => CheckoutPage(catalog: _catalog, cart: _cart, onClearCart: _clearCart, onToggleItem: _toggleItem),
        '/success': (context) => const SuccessPage(), 
      },
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
    );
  }
}

class CatalogPage extends StatelessWidget {
  final List<Product> catalog;
  final Set<int> cart;
  final void Function(int) onToggleItem;

  const CatalogPage({super.key, required this.catalog, required this.cart, required this.onToggleItem});

  String formatRupiah(double value) {
    final int v = value.toInt();
    final s = v.toString();
    var out = '';
    var count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      out = s[i] + out;
      count++;
      if (count % 3 == 0 && i != 0) out = '.' + out;
    }
    return 'Rp ' + out;
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = catalog.where((p) => cart.contains(p.id)).fold(0.0, (s, p) => s + p.price);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dalung Collection'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Lihat Cart',
            icon: const Icon(Icons.checkroom_outlined, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, '/checkout'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${cart.length}',
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: catalog.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = catalog[index];
                final selected = cart.contains(product.id);
                return GestureDetector(
                  onTap: () => onToggleItem(product.id),
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ],
                      border: Border.all(color: selected ? Colors.black : Colors.transparent, width: 1),
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Icon(product.icon, size: 50, color: Colors.black),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product.subtitle,
                                style: const TextStyle(fontSize: 14, color: Colors.grey),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatRupiah(product.price),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Icon(
                            selected ? Icons.check_circle : Icons.circle_outlined,
                            color: selected ? Colors.black : Colors.grey,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total (${cart.length} item):',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      formatRupiah(totalPrice),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/checkout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Lihat Keranjang', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CheckoutPage extends StatelessWidget {
  final List<Product> catalog;
  final Set<int> cart;
  final void Function() onClearCart;
  final void Function(int) onToggleItem;

  const CheckoutPage({
    super.key,
    required this.catalog,
    required this.cart,
    required this.onClearCart,
    required this.onToggleItem,
  });

  String formatRupiah(double value) {
    final int v = value.toInt();
    final s = v.toString();
    var out = '';
    var count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      out = s[i] + out;
      count++;
      if (count % 3 == 0 && i != 0) out = '.' + out;
    }
    return 'Rp ' + out;
  }

  @override
  Widget build(BuildContext context) {
    final cartProducts = catalog.where((p) => cart.contains(p.id)).toList();
    final totalPrice = cartProducts.fold(0.0, (s, p) => s + p.price);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Hapus Semua Item',
            icon: const Icon(Icons.delete_sweep, color: Colors.white),
            onPressed: () {
              if (cart.isNotEmpty) {
                onClearCart();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total (${cart.length} item):',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  formatRupiah(totalPrice),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ],
            ),
          ),
          
          const Divider(), 

          Expanded(
            child: cartProducts.isEmpty 
              ? const Center(child: Text('Keranjang Anda kosong.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: cartProducts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = cartProducts[index];
                    return Dismissible(
                      key: ValueKey(product.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => onToggleItem(product.id),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20.0),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Icon(product.icon, size: 50, color: Colors.black),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.subtitle,
                                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatRupiah(product.price),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: cartProducts.isEmpty ? null : () {
                onClearCart(); 
                
                Navigator.pushReplacementNamed(context, '/success');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
              child: const Text(
                'Bayar Sekarang',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SuccessPage extends StatelessWidget {
  const SuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Sukses'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, 
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.green, size: 100),
              const SizedBox(height: 20),
              const Text(
                'Terima kasih!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Pesanan Anda telah berhasil diproses. Kami akan segera mengirimkannya.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Kembali ke Katalog', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}