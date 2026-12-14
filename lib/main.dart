
import 'package:flutter/material.dart';

void main() {
  runApp(const MiniKatalogApp());
}

class MiniKatalogApp extends StatelessWidget {
  const MiniKatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Katalog',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3157D5),
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  String name;
  String category;
  double price;
  String description;
  IconData icon;
  bool favorite;

  Product({
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
    this.favorite = false,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'Tümü';
  bool showFavorites = false;

  final List<String> categories = [
    'Tümü',
    'Elektronik',
    'Giyim',
    'Ev & Yaşam',
    'Diğer',
  ];

  final List<Product> products = [
    Product(
      name: 'Kablosuz Kulaklık',
      category: 'Elektronik',
      price: 1299,
      description: 'Günlük kullanım için kablosuz kulaklık.',
      icon: Icons.headphones,
    ),
    Product(
      name: 'Akıllı Saat',
      category: 'Elektronik',
      price: 2499,
      description: 'Modern tasarımlı akıllı saat.',
      icon: Icons.watch,
    ),
    Product(
      name: 'Spor Ayakkabı',
      category: 'Giyim',
      price: 1899,
      description: 'Rahat ve şık spor ayakkabı.',
      icon: Icons.directions_run,
    ),
    Product(
      name: 'Masa Lambası',
      category: 'Ev & Yaşam',
      price: 799,
      description: 'Çalışma masaları için modern lamba.',
      icon: Icons.light,
    ),
    Product(
      name: 'Bluetooth Hoparlör',
      category: 'Elektronik',
      price: 999,
      description: 'Taşınabilir kablosuz hoparlör.',
      icon: Icons.speaker,
    ),
    Product(
      name: 'Sırt Çantası',
      category: 'Diğer',
      price: 649,
      description: 'Günlük kullanıma uygun sırt çantası.',
      icon: Icons.backpack,
    ),
  ];

  List<Product> get filteredProducts {
    return products.where((product) {
      final matchesSearch = product.name
          .toLowerCase()
          .contains(searchController.text.toLowerCase());

      final matchesCategory = selectedCategory == 'Tümü' ||
          product.category == selectedCategory;

      final matchesFavorite =
          !showFavorites || product.favorite;

      return matchesSearch &&
          matchesCategory &&
          matchesFavorite;
    }).toList();
  }

  void showProductDialog({Product? product}) {
    final nameController =
        TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
    final descriptionController =
        TextEditingController(text: product?.description ?? '');

    String category = product?.category ?? 'Elektronik';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                product == null ? 'Yeni Ürün Ekle' : 'Ürünü Düzenle',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Ürün adı',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Fiyat (TL)',
                        prefixIcon: Icon(Icons.currency_lira),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                      ),
                      items: categories
                          .where((item) => item != 'Tümü')
                          .map((item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => category = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Açıklama',
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Vazgeç'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final price = double.tryParse(
                      priceController.text.replaceAll(',', '.'),
                    );

                    if (name.isEmpty || price == null || price < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ürün adı ve geçerli fiyat girin.'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      if (product == null) {
                        products.add(
                          Product(
                            name: name,
                            category: category,
                            price: price,
                            description: descriptionController.text.trim(),
                            icon: Icons.inventory_2,
                          ),
                        );
                      } else {
                        product.name = name;
                        product.price = price;
                        product.category = category;
                        product.description =
                            descriptionController.text.trim();
                      }
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showProductDetails(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(product.icon, size: 65, color: Colors.indigo),
            const SizedBox(height: 16),
            Text(
              '${product.price.toStringAsFixed(2)} TL',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Kategori: ${product.category}'),
            const SizedBox(height: 12),
            Text(product.description),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              showProductDialog(product: product);
            },
            child: const Text('Düzenle'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = filteredProducts;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Mini Katalog',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Favoriler',
            onPressed: () {
              setState(() => showFavorites = !showFavorites);
            },
            icon: Icon(
              showFavorites ? Icons.favorite : Icons.favorite_border,
              color: showFavorites ? Colors.red : Colors.indigo,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Ürün Ekle'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ürünlerini keşfet',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${products.length} ürün katalogda kayıtlı',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Ürün ara...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final selected = selectedCategory == category;

                        return ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              selectedCategory = category;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: visibleProducts.isEmpty
                  ? const Center(
                      child: Text('Aradığınız ürün bulunamadı.'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent: 245,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemCount: visibleProducts.length,
                      itemBuilder: (context, index) {
                        final product = visibleProducts[index];

                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => showProductDetails(product),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(
                                      product.icon,
                                      size: 43,
                                      color: Colors.indigo,
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          product.favorite =
                                              !product.favorite;
                                        });
                                      },
                                      icon: Icon(
                                        product.favorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: product.favorite
                                            ? Colors.red
                                            : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  product.category,
                                  style: const TextStyle(
                                    color: Colors.indigo,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${product.price.toStringAsFixed(2)} TL',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: IconButton(
                                    tooltip: 'Ürünü sil',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      setState(() {
                                        products.remove(product);
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
