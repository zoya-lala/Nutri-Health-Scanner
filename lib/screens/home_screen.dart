import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../utils/constants.dart';
import 'product_detail_screen.dart';
import 'scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text(
            AppStrings.appName,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
            child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height - 120,
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const SizedBox(height: 40),
                                const Icon(
                                  Icons.health_and_safety,
                                  size: 100,
                                  color: AppColors.primaryGreen,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  "Know Exactly What You Eat",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "Scan or search food products and get complete nutrition analysis.",
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 40),
                                TextField(
                                  controller: _searchController,
                                  decoration: InputDecoration(
                                    hintText: AppStrings.searchHint,
                                    prefixIcon: const Icon(Icons.search),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      FocusScope.of(context).unfocus();

                                      if (_searchController.text
                                          .trim()
                                          .isEmpty) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Please enter a product name",
                                            ),
                                          ),
                                        );

                                        return;
                                      }

                                      await provider.fetchByName(
                                        _searchController.text.trim(),
                                      );

                                      if (!mounted) return;

                                      if (provider.product != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ProductDetailScreen(),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "No product found",
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text(
                                      "Search Product",
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: OutlinedButton.icon(
                                    icon: const Icon(
                                      Icons.qr_code_scanner,
                                    ),
                                    label: const Text(
                                      "Scan Barcode",
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const ScannerScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 30),
                                if (provider.isLoading)
                                  const CircularProgressIndicator(),
                                if (provider.error.isNotEmpty)
                                  Text(
                                    provider.error,
                                    style: const TextStyle(
                                      color: Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                          )
                        ],
                      ),
                    )))));
  }
}
