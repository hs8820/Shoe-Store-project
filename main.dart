import 'package:flutter/material.dart';

void main() => runApp(const ShoeStoreApp());

/// ------------------- DESIGN TOKENS -------------------
class AppColors {
  static const primary = Color(0xFF2F6FED); // deep confident blue
  static const primaryDark = Color(0xFF1E4FC4);
  static const accent = Color(0xFFFF7A45); // warm coral for price/CTA pop
  static const background = Color(0xFFF6F7FB); // soft neutral backdrop
  static const surface = Colors.white;
  static const textPrimary = Color(0xFF1B1D28);
  static const textSecondary = Color(0xFF8A8D9F);
  static const divider = Color(0xFFEDEEF3);
  static const danger = Color(0xFFFF4D4F);
  static const star = Color(0xFFFFB020);
}

class ShoeStoreApp extends StatelessWidget {
  const ShoeStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shoe Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      ),
      home: const ProductDetailScreen(),
    );
  }
}

/// ------------------- MODEL -------------------
class Product {
  final String name;
  final String brand;
  final String description;
  final double price;
  final double? originalPrice;
  final double rating; // expected range 0.0–5.0
  final int reviewCount;
  final String imageUrl; // thumbnail, used in lists/cart
  final List<String> gallery; // full-size images for the detail carousel

  Product({
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    this.originalPrice,
    double rating = 4.5,
    this.reviewCount = 128,
    required this.imageUrl,
    List<String>? gallery,
  })  : rating = rating.clamp(0.0, 5.0),
        gallery = gallery ?? [imageUrl];
}

/// Sample catalog — replace with data from your backend/API.
final List<Product> sampleProducts = [
  Product(
    name: 'Nordstrom Suede Oxford',
    brand: 'Fahad',
    description:
        'A refined suede oxford built for everyday wear. Cushioned insole, '
        'breathable lining, and a flexible outsole keep every step comfortable '
        'whether you\'re at the office or out for the evening.',
    price: 214.0,
    originalPrice: 260.0,
    rating: 5.5, // values above 5 are clamped automatically
    reviewCount: 342,
    imageUrl: 'https://images.unsplash.com/photo-1560343090-f0409e92791a?w=600',
    gallery: [
      'https://images.unsplash.com/photo-1560343090-f0409e92791a?w=700',
      'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=700',
      'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=700',
      'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=700',
    ],
  ),
  Product(
    name: 'Brasher Traveller',
    brand: 'Brasher',
    description:
        'A rugged, all-terrain hiking shoe with a reinforced toe cap and '
        'waterproof membrane, built for long trails and unpredictable weather.',
    price: 200.0,
    rating: 4.3,
    reviewCount: 98,
    imageUrl: 'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=600',
    gallery: [
      'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=700',
      'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=700',
    ],
  ),
  Product(
    name: 'Street Trend Runner',
    brand: 'Streetwear Co.',
    description:
        'A lightweight everyday sneaker with a breathable knit upper and '
        'responsive foam sole for all-day comfort on the street.',
    price: 25.0,
    originalPrice: 40.0,
    rating: 4.0,
    reviewCount: 56,
    imageUrl: 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=600',
    gallery: [
      'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=700',
      'https://images.unsplash.com/photo-1560343090-f0409e92791a?w=700',
    ],
  ),
  Product(
    name: 'Nike Air Classic',
    brand: 'Nike',
    description:
        'The everyday classic. A clean leather upper, iconic silhouette, and '
        'a cushioned midsole made for comfort that lasts all day.',
    price: 25.0,
    rating: 4.8,
    reviewCount: 512,
    imageUrl: 'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=600',
    gallery: [
      'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=700',
      'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=700',
    ],
  ),
];

/// Tiny in-memory cart so the two screens can share state.
/// Swap for Provider/Riverpod/Bloc in a production app.
class CartRepository {
  CartRepository._();
  static final CartRepository instance = CartRepository._();

  final List<CartItem> items = [
    CartItem(
      product: Product(
        name: 'Brasher Traveller',
        brand: 'Brasher',
        description: '',
        price: 200.0,
        imageUrl:
            'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=300',
      ),
      quantity: 1,
    ),
    CartItem(
      product: Product(
        name: 'Ugly Shoe Trends 2018',
        brand: 'Streetwear Co.',
        description: '',
        price: 25.0,
        imageUrl:
            'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=300',
      ),
      quantity: 1,
    ),
    CartItem(
      product: Product(
        name: 'Nike Air Classic',
        brand: 'Nike',
        description: '',
        price: 25.0,
        imageUrl:
            'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=300',
      ),
      quantity: 1,
    ),
  ];

  void add(Product p) {
    final existing = items.indexWhere((i) => i.product.name == p.name);
    if (existing != -1) {
      items[existing].quantity++;
    } else {
      items.add(CartItem(product: p, quantity: 1));
    }
  }

  void removeAt(int index) => items.removeAt(index);

  double get subtotal =>
      items.fold(0.0, (sum, i) => sum + i.product.price * i.quantity);
  double get delivery => items.isEmpty ? 0 : 8.0;
  double get total => subtotal + delivery;
}

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, required this.quantity});
}

/// ------------------- PRODUCT DETAIL SCREEN -------------------
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _currentImage = 0;
  int _selectedSize = 2;
  bool _isFavorite = false;

  final Product product = Product(
    name: 'Nordstrom Suede Oxford',
    brand: 'NORDSTROM',
    description:
        'A refined suede oxford built for everyday wear. Cushioned insole, '
        'breathable lining, and a flexible outsole keep every step comfortable '
        'whether you\'re at the office or out for the evening.',
    price: 214.0,
    originalPrice: 260.0,
    rating: 4.7,
    reviewCount: 342,
    imageUrl: 'https://images.unsplash.com/photo-1560343090-f0409e92791a?w=600',
  );

  // A variety of shoe photos for the gallery.
  final List<String> galleryImages = [
    'https://images.unsplash.com/photo-1560343090-f0409e92791a?w=700',
    'https://images.unsplash.com/photo-1549298916-b41d501d3772?w=700',
    'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=700',
    'https://images.unsplash.com/photo-1600185365483-26d7a4cc7519?w=700',
  ];

  final List<String> sizes = ['7', '8', '9', '10', '11'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ---- Top bar ----
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 50, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleIconButton(
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.maybePop(context),
                ),
                _circleIconButton(
                  icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
                  iconColor: _isFavorite ? AppColors.danger : AppColors.textPrimary,
                  onTap: () => setState(() => _isFavorite = !_isFavorite),
                ),
              ],
            ),
          ),

          // ---- Scrollable body ----
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image showcase card with gradient backdrop
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Decorative gradient blob behind the shoe
                      Container(
                        height: 260,
                        width: 260,
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.10),
                              AppColors.primary.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 300,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: galleryImages.length,
                          onPageChanged: (index) =>
                              setState(() => _currentImage = index),
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Center(
                              child: Image.network(
                                galleryImages[index],
                                height: 230,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image, size: 140),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Pill-style page indicator
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        galleryImages.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 6,
                          width: _currentImage == index ? 20 : 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            color: _currentImage == index
                                ? AppColors.primary
                                : AppColors.primary.withOpacity(0.18),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Detail card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.brand,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Rating row
                        Row(
                          children: [
                            ...List.generate(5, (i) {
                              final filled = i < product.rating.floor();
                              final half =
                                  !filled && i < product.rating && product.rating % 1 != 0;
                              return Icon(
                                half ? Icons.star_half : (filled ? Icons.star : Icons.star_border),
                                size: 17,
                                color: AppColors.star,
                              );
                            }),
                            const SizedBox(width: 8),
                            Text(
                              '${product.rating}  (${product.reviewCount} reviews)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Price row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${product.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent,
                              ),
                            ),
                            if (product.originalPrice != null) ...[
                              const SizedBox(width: 8),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '\$${product.originalPrice!.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Size selector
                        const Text(
                          'Select size',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: sizes.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final selected = _selectedSize == index;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedSize = index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected ? AppColors.primary : AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected ? AppColors.primary : AppColors.divider,
                                    ),
                                  ),
                                  child: Text(
                                    sizes[index],
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: selected ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 22),

                        const Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ---- Bottom checkout bar ----
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total amount',
                        style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      CartRepository.instance.add(product);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartListScreen()),
                      );
                    },
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text(
                      'ADD TO CART',
                      style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = AppColors.textPrimary,
  }) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}

/// ------------------- CART LIST SCREEN -------------------
class CartListScreen extends StatefulWidget {
  const CartListScreen({super.key});

  @override
  State<CartListScreen> createState() => _CartListScreenState();
}

class _CartListScreenState extends State<CartListScreen> {
  void _removeItem(int index) {
    setState(() => CartRepository.instance.removeAt(index));
  }

  void _changeQuantity(int index, int delta) {
    setState(() {
      final item = CartRepository.instance.items[index];
      final newQty = item.quantity + delta;
      if (newQty <= 0) {
        CartRepository.instance.removeAt(index);
      } else {
        item.quantity = newQty;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = CartRepository.instance.items;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ---- Header ----
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 50, 20, 20),
            child: Row(
              children: [
                Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: Colors.black.withOpacity(0.1),
                  child: InkWell(
                    onTap: () => Navigator.maybePop(context),
                    customBorder: const CircleBorder(),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(Icons.arrow_back, size: 20, color: AppColors.textPrimary),
                    ),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'My Cart',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),

          // ---- List ----
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shopping_bag_outlined,
                            size: 56, color: AppColors.textSecondary.withOpacity(0.4)),
                        const SizedBox(height: 12),
                        const Text(
                          'Your cart is empty',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                color: AppColors.background,
                                child: Image.network(
                                  item.product.imageUrl,
                                  width: 68,
                                  height: 68,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox(
                                    width: 68,
                                    height: 68,
                                    child: Icon(Icons.image, color: AppColors.textSecondary),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.brand,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.5,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        '\$${item.product.price.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                      const Spacer(),
                                      _quantityStepper(index, item.quantity),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () => _removeItem(index),
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: AppColors.danger.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 15, color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // ---- Order summary ----
          if (items.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _summaryRow('Subtotal', CartRepository.instance.subtotal),
                    const SizedBox(height: 8),
                    _summaryRow('Delivery', CartRepository.instance.delivery),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppColors.divider),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '\$${CartRepository.instance.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {},
                        child: const Text(
                          'CHECKOUT',
                          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary)),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _quantityStepper(int index, int quantity) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepperButton(Icons.remove, () => _changeQuantity(index, -1)),
          SizedBox(
            width: 22,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          _stepperButton(Icons.add, () => _changeQuantity(index, 1)),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 14, color: AppColors.textPrimary),
      ),
    );
  }
}
