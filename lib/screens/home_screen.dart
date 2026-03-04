import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:ui';
import '../models/product.dart';
import '../models/dummy_data.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> allProducts = [];
  List<Product> displayedProducts = [];
  List<CartItem> cartItems = [];

  final List<String> categories = [
    'All',
    'Computer',
    'Phone',
    'Accessory',
    'Audio',
  ];
  String selectedCategory = 'All';
  String searchQuery = '';

  // YENİ: Sıralama durumunu tutan değişken
  String _currentSort = 'Default';

  @override
  void initState() {
    super.initState();
    List<dynamic> decodedJson = jsonDecode(rawJsonData);
    allProducts = decodedJson.map((json) => Product.fromJson(json)).toList();
    displayedProducts = List.from(allProducts);
  }

  // GÜNCELLENDİ: Filtreleme ve Sıralama (Sorting) Algoritması
  void _applyFilters() {
    // Önce orijinal listenin bir kopyasını alıyoruz ki asıl veri bozulmasın
    List<Product> results = List.from(allProducts);

    // Kategori Filtresi
    if (selectedCategory != 'All') {
      results = results.where((p) => p.category == selectedCategory).toList();
    }

    // Arama Filtresi
    if (searchQuery.isNotEmpty) {
      results = results
          .where(
            (p) => p.title.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }

    // YENİ: Sıralama Algoritması
    if (_currentSort == 'Lowest Price') {
      results.sort((a, b) => a.price.compareTo(b.price)); // Ucuzdan pahalıya
    } else if (_currentSort == 'Highest Price') {
      results.sort((a, b) => b.price.compareTo(a.price)); // Pahalıdan ucuza
    } else if (_currentSort == 'Name (A-Z)') {
      results.sort((a, b) => a.title.compareTo(b.title)); // Alfabetik
    }

    setState(() => displayedProducts = results);
  }

  // YENİ: Ekranın altından açılan sıralama menüsü (Bottom Sheet)
  void _showSortBottomSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor:
          Colors.transparent, // Köşeleri yuvarlatmak için transparan yapıyoruz
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Sort By',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 16),
              _buildSortOption('Default', Icons.format_list_bulleted, theme),
              _buildSortOption('Lowest Price', Icons.arrow_downward, theme),
              _buildSortOption('Highest Price', Icons.arrow_upward, theme),
              _buildSortOption('Name (A-Z)', Icons.sort_by_alpha, theme),
              const SizedBox(height: 20), // Alt boşluk
            ],
          ),
        );
      },
    );
  }

  // Bottom Sheet içindeki tıklanabilir seçenekleri üreten yardımcı widget
  Widget _buildSortOption(String title, IconData icon, ThemeData theme) {
    final isSelected = _currentSort == title;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.1)
              : Colors.grey.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isSelected ? theme.colorScheme.primary : Colors.grey,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.secondary,
          fontSize: 16,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : null,
      onTap: () {
        setState(() {
          _currentSort = title;
        });
        _applyFilters();
        Navigator.pop(context); // Seçim yapılınca menüyü kapat
      },
    );
  }

  Route _createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  void _addToCart(Product product) {
    setState(() {
      int index = cartItems.indexWhere((item) => item.product.id == product.id);
      if (index != -1) {
        cartItems[index].quantity++;
      } else {
        cartItems.add(CartItem(product: product));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    int totalItems = cartItems.fold(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 120.0,
                floating: true,
                pinned: false,
                backgroundColor: theme.scaffoldBackgroundColor,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  title: Text(
                    'Discover',
                    style: TextStyle(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      Icons.favorite_border,
                      color: theme.colorScheme.secondary,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        _createRoute(
                          FavoritesScreen(
                            allProducts: allProducts,
                            onUpdate: () => setState(() {}),
                          ),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0, left: 8.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          _createRoute(
                            CartScreen(
                              cartItems: cartItems,
                              onUpdate: () => setState(() {}),
                            ),
                          ),
                        );
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              color: theme.colorScheme.secondary,
                              size: 24,
                            ),
                          ),
                          if (cartItems.isNotEmpty)
                            Positioned(
                              right: 0,
                              top: 4,
                              child: CircleAvatar(
                                radius: 8,
                                backgroundColor: theme.colorScheme.primary,
                                child: Text(
                                  '$totalItems',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      // GÜNCELLENDİ: Arama Çubuğu ve Sıralama (Sort) Butonu yan yana
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              onChanged: (value) {
                                searchQuery = value;
                                _applyFilters();
                              },
                              decoration: InputDecoration(
                                hintText: 'Search devices...',
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Colors.grey,
                                ),
                                filled: true,
                                fillColor: theme.colorScheme.surface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap:
                                _showSortBottomSheet, // Tıklayınca Bottom Sheet açılır
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.colorScheme.primary
                                        .withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.tune,
                                color: theme.colorScheme.surface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            bool isSelected =
                                selectedCategory == categories[index];
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedCategory = categories[index];
                                });
                                _applyFilters();
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(right: 10),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.colorScheme.secondary
                                      : theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Center(
                                  child: Text(
                                    categories[index],
                                    style: TextStyle(
                                      color: isSelected
                                          ? theme.colorScheme.surface
                                          : theme.colorScheme.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ).copyWith(bottom: 100),
                sliver: displayedProducts.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Center(child: Text("No products found.")),
                      )
                    : SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final product = displayedProducts[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                _createRoute(
                                  DetailScreen(
                                    product: product,
                                    onAddToCart: (p) => _addToCart(p),
                                  ),
                                ),
                              ).then((_) => setState(() {}));
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(24),
                                              ),
                                          child: Hero(
                                            tag: product.id,
                                            child: Image.network(
                                              product.imageUrl,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                product.isFavorite =
                                                    !product.isFavorite;
                                              });
                                            },
                                            child: CircleAvatar(
                                              backgroundColor: theme
                                                  .colorScheme
                                                  .surface
                                                  .withOpacity(0.8),
                                              radius: 15,
                                              child: Icon(
                                                product.isFavorite
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color: product.isFavorite
                                                    ? Colors.redAccent
                                                    : Colors.grey,
                                                size: 18,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: theme.colorScheme.secondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '\$${product.price.toInt()}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 16,
                                                color:
                                                    theme.colorScheme.secondary,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                _addToCart(product);
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      '${product.title} added to cart!',
                                                    ),
                                                    behavior: SnackBarBehavior
                                                        .floating,
                                                    backgroundColor: theme
                                                        .colorScheme
                                                        .primary,
                                                    duration: const Duration(
                                                      milliseconds: 500,
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: theme
                                                      .colorScheme
                                                      .secondary,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.add,
                                                  color:
                                                      theme.colorScheme.surface,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }, childCount: displayedProducts.length),
                      ),
              ),
            ],
          ),

          if (cartItems.isNotEmpty)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white24,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$totalItems',
                                style: TextStyle(
                                  color: theme.colorScheme.surface,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Items in Cart',
                              style: TextStyle(
                                color: theme.colorScheme.surface,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.surface,
                            foregroundColor: theme.colorScheme.secondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              _createRoute(
                                CartScreen(
                                  cartItems: cartItems,
                                  onUpdate: () => setState(() {}),
                                ),
                              ),
                            );
                          },
                          child: const Text('View Cart'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
