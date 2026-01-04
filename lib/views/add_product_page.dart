import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:litch/const.dart';
import 'package:litch/controller/product.dart';

import '../models/product_model.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mrpController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _ratingController = TextEditingController();

  // Dropdown selections
  String? _selectedCategory;
  String? _selectedSubCategory;
  String? _selectedClothType;
  String? _selectedColor;
  String? _availability = 'In Stock';

  // Tags / Features
  final List<String> _availableTags = [
    'Recommended',
    'Trending',
    'Best Seller',
    'Limited Edition',
  ];
  List<String> _selectedTags = [];

  // Images
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  // Options
  final List<String> _categories = ['Men', 'Women', 'Unisex'];

  final Map<String, List<String>> _subCategories = {
    'Men': [
      'TShirt',
      'Oversize TShirt',
      'Customizable TShirt',
      'Shirt',
      'Jeans',
      'Hoodie',
      'Sweatshirt',
      'Shorts',
      'Jacket',
      'Shoes',
      'Trousers',
      'Track Pants',
    ],
    'Women': [
      'Dresses',
      'Tops',
      'Jeans',
      'Kurtas',
      'Sarees',
      'Skirts',
      'TShirts',
      'Oversize TShirt',
      'Customizable TShirt',
      'Leggings',
      'Shorts',
      'Jackets',
      'Sweatshirt',
      'Palazzos',
      'Shoes',
      'Trousers',
      'Track Pants',
      'Hoodie',
    ],
    'Unisex': [
      'Tshirt',
      'Oversize Tshirt',
      'Customizable Tshirt',
      'Hoodie',
      'Sweatshirt',
      'Shorts',
      'Jacket',
      'Shoes',
      'Trousers',
      'Track Pants',
    ],
  };

  final List<String> _clothTypes = [
    'Cotton',
    'Polyester',
    'Silk',
    'Wool',
    'Denim',
    'Linen',
    'Rayon',
    'Nylon',
    'Leather',
    'Velvet',
  ];

  final List<String> _allColors = [
    'Red',
    'Blue',
    'Black',
    'White',
    'Green',
    'Yellow',
    'Pink',
    'Grey',
    'Brown',
    'Orange',
    'Purple',
    'Violet',
    'Beige',
    'Maroon',
    'Cyan',
    'Magenta',
    'Olive',
    'Navy',
    'Teal',
    'Indigo',
    'Turquoise',
    'Lime',
    'Peach',
    'Silver',
    'Gold',
  ];

  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  final Map<String, TextEditingController> _stockControllers = {};

  @override
  void initState() {
    super.initState();
    for (var size in _sizes) {
      _stockControllers[size] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _stockControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage(imageQuality: 80);
    if (pickedFiles != null) {
      setState(() {
        _selectedImages.addAll(pickedFiles.map((e) => File(e.path)).toList());
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<Uint8List?> _compressImage(File file) async {
    int quality = 90;
    Uint8List? compressedBytes = await file.readAsBytes();

    while (compressedBytes!.lengthInBytes > 100 * 1024 && quality > 10) {
      compressedBytes = await FlutterImageCompress.compressWithList(
        compressedBytes,
        quality: quality,
      );
      quality -= 10;
    }
    return compressedBytes;
  }

  Future<String> _uploadImageToFirebase(
    Uint8List imageData,
    String fileName,
  ) async {
    final ref = FirebaseStorage.instance.ref().child('$fileName');
    final uploadTask = await ref.putData(
      imageData,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  bool isUploading = false;
  Future<void> _saveProduct() async {
    if (isUploading) return;
    setState(() {
      isUploading = true;
    });
    if (!_formKey.currentState!.validate()) {
      setState(() {
        isUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      if (_selectedImages.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one image')),
        );
        setState(() {
          isUploading = false;
        });
        return;
      }
      if (_selectedImages.length < 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one image')),
        );
        setState(() {
          isUploading = false;
        });
        return;
      }
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uploading product... Please wait')),
        );

        final String productId =
            'PROD_${DateTime.now().millisecondsSinceEpoch}';

        // Upload images
        List<String> imageUrls = [];
        for (int i = 0; i < _selectedImages.length; i++) {
          final compressed = await _compressImage(_selectedImages[i]);
          if (compressed == null) continue;
          final url = await _uploadImageToFirebase(
            compressed,
            'products/$productId/${productId}_$i.jpg',
          );
          imageUrls.add(url);
        }

        // Size-wise stock
        final Map<String, int> sizeStock = {};
        _stockControllers.forEach((size, controller) {
          final text = controller.text.trim();
          if (text.isNotEmpty) sizeStock[size] = int.parse(text);
        });

        // Parse numbers
        final double mrp = double.tryParse(_mrpController.text.trim()) ?? 0;
        final double discountPercent =
            double.tryParse(_discountController.text.trim()) ?? 0;

        // Upload to Firestore
        await FirebaseFirestore.instance
            .collection('products')
            .doc(productId)
            .set({
              'productId': productId,
              'name': _nameController.text.trim().toLowerCase(),
              'mrp': mrp,
              'discountPercent': discountPercent,
              'category': _selectedCategory?.toLowerCase(),
              'subCategory': _selectedSubCategory?.toLowerCase(),
              'clothType': _selectedClothType?.toLowerCase(),
              'color': _selectedColor?.toLowerCase(),
              'availability': _availability,
              'description': _descriptionController.text.trim().toLowerCase(),
              'sizes': sizeStock,
              'rating': _ratingController.text.isEmpty
                  ? 0.0
                  : double.parse(_ratingController.text.trim()),
              'images': imageUrls,
              'tags': _selectedTags.map((e) => e.toLowerCase()).toList(),
              'createdAt': Timestamp.now(),
            });
        final newProduct = Product(
          productId: productId,
          name: _nameController.text.trim(),
          mrp: mrp,
          discountPercent: discountPercent,
          category: _selectedCategory,
          subCategory: _selectedSubCategory,
          clothType: _selectedClothType,
          color: _selectedColor,
          availability: _availability ?? 'In Stock',
          description: _descriptionController.text.trim(),
          sizes: sizeStock,
          rating: 0.0,
          images: imageUrls,
          tags: _selectedTags,
          createdAt: Timestamp.now(),
        );
        final ProductController productController = ProductController();
        productController.addProduct(newProduct);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Product added successfully!')),
        );

        _formKey.currentState!.reset();
        setState(() {
          _selectedImages.clear();
          _selectedCategory = null;
          _selectedSubCategory = null;
          _selectedClothType = null;
          _selectedColor = null;
          _availability = 'In Stock';
          _selectedTags.clear();
          _stockControllers.forEach((key, controller) => controller.clear());
        });
        setState(() {
          isUploading = false;
        });
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: black,
          appBar: AppBar(
            title: Text('Add New Product', style: TextStyle(fontSize: 20.sp)),
            backgroundColor: buttonTheme,
            foregroundColor: Colors.white,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Images
                  Text(
                    'Product Images',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ..._selectedImages.asMap().entries.map((entry) {
                        final index = entry.key;
                        final image = entry.value;
                        return Stack(
                          alignment: Alignment.topRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                image,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _removeImage(index),
                              child: Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.red,
                                ),
                                margin: const EdgeInsets.all(4),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                      GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add_a_photo,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Product Name
                  TextFormField(
                    controller: _nameController,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r"[a-zA-Z0-9\s\-\_\.\(\)₹]"),
                      ),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter product name'
                        : null,
                    style: TextStyle(color: textColor),
                  ),

                  const SizedBox(height: 16),

                  // MRP
                  TextFormField(
                    controller: _mrpController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'MRP INC TAX (₹)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter MRP' : null,
                    style: TextStyle(color: textColor),
                  ),
                  const SizedBox(height: 16),

                  // Discount %
                  TextFormField(
                    controller: _discountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Discount (%)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter discount' : null,
                    style: TextStyle(color: textColor),
                  ),
                  const SizedBox(height: 16),

                  // Category
                  DropdownButtonFormField<String>(
                    dropdownColor: appTheme,
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories
                        .map(
                          (cat) =>
                              DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    style: TextStyle(color: textColor),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value;
                        _selectedSubCategory = null;
                        _selectedClothType = null;
                      });
                    },
                    validator: (v) => v == null ? 'Select a category' : null,
                  ),
                  const SizedBox(height: 16),

                  // Subcategory
                  DropdownButtonFormField<String>(
                    dropdownColor: appTheme,
                    style: TextStyle(color: textColor),
                    value: _selectedSubCategory,
                    decoration: const InputDecoration(
                      labelText: 'Subcategory',
                      border: OutlineInputBorder(),
                    ),
                    items: _selectedCategory == null
                        ? []
                        : _subCategories[_selectedCategory!]!
                              .map(
                                (sub) => DropdownMenuItem(
                                  value: sub,
                                  child: Text(sub),
                                ),
                              )
                              .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedSubCategory = value),
                    validator: (v) => v == null ? 'Select a subcategory' : null,
                  ),
                  const SizedBox(height: 16),

                  // Cloth Type
                  DropdownButtonFormField<String>(
                    dropdownColor: appTheme,
                    style: TextStyle(color: textColor),
                    value: _selectedClothType,
                    decoration: const InputDecoration(
                      labelText: 'Cloth Type',
                      border: OutlineInputBorder(),
                    ),
                    items: _clothTypes
                        .map(
                          (type) =>
                              DropdownMenuItem(value: type, child: Text(type)),
                        )
                        .toList(),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'select cloth type' : null,
                    onChanged: (value) =>
                        setState(() => _selectedClothType = value),
                  ),
                  const SizedBox(height: 16),

                  // Color
                  DropdownButtonFormField<String>(
                    dropdownColor: appTheme,
                    style: TextStyle(color: textColor),
                    value: _selectedColor,
                    decoration: const InputDecoration(
                      labelText: 'Color',
                      border: OutlineInputBorder(),
                    ),
                    items: _allColors
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedColor = value),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'select color' : null,
                  ),
                  const SizedBox(height: 16),

                  // Availability
                  DropdownButtonFormField<String>(
                    dropdownColor: appTheme,
                    style: TextStyle(color: textColor),
                    value: _availability,
                    decoration: const InputDecoration(
                      labelText: 'Availability',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'In Stock',
                        child: Text('In Stock'),
                      ),
                      DropdownMenuItem(
                        value: 'Out of Stock',
                        child: Text('Out of Stock'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _availability = v),
                  ),
                  const SizedBox(height: 16),

                  // Tags
                  Text(
                    'Tags / Features',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: _availableTags.map((tag) {
                      final selected =
                          _selectedTags.isNotEmpty && _selectedTags[0] == tag;
                      return ChoiceChip(
                        label: Text(tag),
                        selected: selected,
                        onSelected: (val) {
                          setState(() {
                            _selectedTags.clear();
                            if (val)
                              _selectedTags.add(tag); // only one tag allowed
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Stock by Size
                  Text(
                    'Stock by Size',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 3.5,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: _sizes.map((size) {
                      return TextFormField(
                        controller: _stockControllers[size],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Size $size Stock',
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Enter stock' : null,
                        style: TextStyle(color: textColor),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r"[a-zA-Z0-9\s\-\_\.\,\(\)₹]"),
                      ),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter description'
                        : null,
                    style: TextStyle(color: textColor),
                  ),

                  const SizedBox(height: 30),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await _saveProduct();
                      },
                      icon: Icon(Icons.save, color: black),
                      label: Text(
                        isUploading ? "Please wait..." : 'Add Product',
                        style: TextStyle(color: black),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonTheme,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
