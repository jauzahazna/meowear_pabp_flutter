import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../providers/product_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import 'login_screen.dart';
import 'product_form_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<String> categories = ["Semua", "Baju", "Aksesoris", "Sale"];

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<ProductProvider>(context, listen: false).fetchProducts());
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);

    final List<Widget> _children = [
      _buildHomeContent(productProvider),
      _buildSearchContent(productProvider),
      CartScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      appBar: _currentIndex == 0 || _currentIndex == 1
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: Text(
                'MEOWEAR',
                style: TextStyle(color: Colors.black, letterSpacing: 4, fontWeight: FontWeight.w300),
              ),
              actions: [
                IconButton(
                  icon: Stack(
                    children: [
                      Icon(Icons.shopping_bag_outlined, color: Colors.black),
                      if (cartProvider.totalItems > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                            constraints: BoxConstraints(minWidth: 14, minHeight: 14),
                            child: Text(
                              '${cartProvider.totalItems}',
                              style: TextStyle(color: Colors.white, fontSize: 8),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                    ],
                  ),
                  onPressed: () {
                    setState(() {
                      _currentIndex = 2; // Pindah ke tab Cart
                    });
                  },
                ),
              ],
            )
          : null,
      body: IndexedStack(
        index: _currentIndex,
        children: _children,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey[400],
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(icon: Icon(_currentIndex == 0 ? Icons.home : Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                Icon(_currentIndex == 2 ? Icons.shopping_bag : Icons.shopping_bag_outlined),
                if (cartProvider.totalItems > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                      constraints: BoxConstraints(minWidth: 12, minHeight: 12),
                    ),
                  )
              ],
            ),
            label: 'Cart',
          ),
          BottomNavigationBarItem(icon: Icon(_currentIndex == 3 ? Icons.person : Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHomeContent(ProductProvider productProvider) {
    return Column(
      children: [
        // Categories
        Container(
          height: 50,
          margin: EdgeInsets.only(top: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = productProvider.selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) => productProvider.setSelectedCategory(category),
                  selectedColor: Colors.black,
                  backgroundColor: Colors.grey[100],
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontSize: 13,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  side: BorderSide.none,
                  showCheckmark: false,
                ),
              );
            },
          ),
        ),
        Expanded(child: _buildBody(productProvider)),
      ],
    );
  }

  Widget _buildSearchContent(ProductProvider productProvider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Cari produk favoritmu...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400], size: 20),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (value) {
                productProvider.setSearchQuery(value);
              },
            ),
          ),
        ),
        Expanded(child: _buildBody(productProvider)),
      ],
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.isLoading) {
      return Center(
        child: SpinKitFadingCircle(color: Colors.black, size: 40.0),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text(provider.error!, style: TextStyle(color: Colors.grey[600])),
            SizedBox(height: 16),
            TextButton(
              onPressed: () => provider.fetchProducts(),
              child: Text('Coba Lagi', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    }

    if (provider.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey[200]),
            SizedBox(height: 16),
            Text('Tidak ada produk ditemukan', style: TextStyle(color: Colors.grey[400])),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: provider.products.length,
        itemBuilder: (context, index) {
          return ProductCard(product: provider.products[index], index: index);
        },
      ),
    );
  }
}
