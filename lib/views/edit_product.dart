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
import 'package:provider/provider.dart';
import '../models/product_model.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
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
  String? _availability;
  String? _selectedTag;

  // Tags / Features
  final List<String> _availableTags = [
    'Recommended',
    'Trending',
    'Best Seller',
    'Limited Edition',
  ];
  List<String> _selectedTags = [];

  // Images
  final List<File> _newImages = [];
  final List<String> _existingImages = [];
  final ImagePicker _picker = ImagePicker();

  // Options
  final List<String> _categories = ['Men', 'Women', 'Unisex'];

  final Map<String, List<String>> _subCategories = {
    'Men': [
      'Tshirt',
      'Oversize Tshirt',
      'Customizable Tshirt',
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
      'Tshirts',
      'Oversize Tshirt',
      'Customizable Tshirt',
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

  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    final product = widget.product;

    // Initialize controllers
    _nameController.text = product.name;
    _mrpController.text = product.mrp.toStringAsFixed(2);
    _discountController.text = product.discountPercent.toStringAsFixed(2);
    _descriptionController.text = product.description;
    _ratingController.text = product.rating.toStringAsFixed(1);

    // Convert lowercase to Title Case for dropdown display
    _selectedCategory = _toTitleCase(product.category);
    _selectedSubCategory = _toTitleCase(product.subCategory);
    _selectedClothType = _toTitleCase(product.clothType);
    _selectedColor = _toTitleCase(product.color);
    _availability = product.availability;

    _selectedTags = product.tags.map((tag) => _toTitleCase(tag)).toList();

    _existingImages.addAll(product.images);

    for (var size in _sizes) {
      _stockControllers[size] = TextEditingController(
        text: product.sizes[size]?.toString() ?? '',
      );
    }
  }

  String _toTitleCase(String? val) {
    if (val == null || val.isEmpty) return '';
    return val[0].toUpperCase() + val.substring(1).toLowerCase();
  }

  String _toLowerCase(String? val) {
    if (val == null) return '';
    return val.toLowerCase();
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
        _newImages.addAll(pickedFiles.map((e) => File(e.path)).toList());
      });
    }
  }

  void _removeNewImage(int index) {
    setState(() {
      _newImages.removeAt(index);
    });
  }

  Future<void> _removeExistingImage(int index) async {
    final imageUrl = _existingImages[index];

    // Confirm deletion with user
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero, // NO ROUNDED CORNERS
        ),
        insetPadding: EdgeInsets.zero, // REDUCE OUTSIDE PADDING
        titlePadding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          8,
        ), // SMALL TITLE PADDING
        contentPadding: const EdgeInsets.fromLTRB(
          16,
          4,
          16,
          0,
        ), // SMALL CONTENT PADDING
        actionsPadding: const EdgeInsets.fromLTRB(
          8,
          0,
          8,
          4,
        ), // SMALL ACTION BUTTON PADDING

        title: const Text('Remove image'),
        content: const Text('Delete this image permanently?'),

        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Deleting image...')));

    final ref = FirebaseStorage.instance.refFromURL(imageUrl);
    await ref.delete();
    await FirebaseFirestore.instance
        .collection('products')
        .doc(widget.product.productId)
        .update({
          "images": FieldValue.arrayRemove([imageUrl]),
        });
    setState(() {
      _existingImages.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Image deleted from storage')),
    );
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
    final ref = FirebaseStorage.instance.ref().child(fileName);
    final uploadTask = await ref.putData(
      imageData,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> _updateProduct() async {
    if (isUploading) return;

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    if (_existingImages.isEmpty && _newImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one image')),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      List<String> newImageUrls = [];
      for (int i = 0; i < _newImages.length; i++) {
        final compressed = await _compressImage(_newImages[i]);
        if (compressed == null) continue;
        final url = await _uploadImageToFirebase(
          compressed,
          'products/${widget.product.productId}/update_${DateTime.now().millisecondsSinceEpoch}_$i.jpg',
        );
        newImageUrls.add(url);
      }

      final List<String> allImageUrls = [..._existingImages, ...newImageUrls];

      final Map<String, int> sizeStock = {};
      _stockControllers.forEach((size, controller) {
        final text = controller.text.trim();
        if (text.isNotEmpty) sizeStock[size] = int.parse(text);
      });

      final double mrp = double.tryParse(_mrpController.text.trim()) ?? 0;
      final double discountPercent =
          double.tryParse(_discountController.text.trim()) ?? 0;

      final updatedProduct = Product(
        productId: widget.product.productId,
        name: _nameController.text.trim(),
        mrp: mrp,
        discountPercent: discountPercent,
        category: _toLowerCase(_selectedCategory),
        subCategory: _toLowerCase(_selectedSubCategory),
        clothType: _toLowerCase(_selectedClothType),
        color: _toLowerCase(_selectedColor),
        availability: _availability ?? 'In Stock',
        description: _descriptionController.text.trim(),
        sizes: sizeStock,
        rating: double.tryParse(_ratingController.text.trim()) ?? 0.0,
        images: allImageUrls,
        tags: _selectedTags.map((tag) => _toLowerCase(tag)).toList(),
        createdAt: widget.product.createdAt,
      );

      await context.read<ProductController>().updateProduct(updatedProduct);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Product updated successfully!')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error: $e')));
    } finally {
      setState(() {
        isUploading = false;
      });
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: _deleteProduct,
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct() async {
    try {
      for (final imageUrl in widget.product.images) {
        try {
          final ref = FirebaseStorage.instance.refFromURL(imageUrl);
          await ref.delete();
        } on FirebaseException catch (e) {
          if (e.code == 'object-not-found') {
            // Image already deleted or doesn't exist — ignore
            debugPrint('Image not found, skipping: $imageUrl');
          } else {
            rethrow; // real error → stop execution
          }
        }
      }

      // ✅ Always delete Firestore document
      await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.product.productId)
          .delete();

      // ✅ Update local state
      final controller = context.read<ProductController>();
      controller.products.removeWhere(
        (p) => p.productId == widget.product.productId,
      );
      controller.notifyListeners();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Product deleted successfully!')),
      );

      Navigator.pop(context); // Close dialog
      Navigator.pop(context); // Back to products list
    } catch (e) {
      debugPrint('Delete failed: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ Error deleting product')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: black,
        appBar: AppBar(
          title: Text('Edit Product', style: TextStyle(fontSize: 20.sp)),
          backgroundColor: buttonTheme,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _showDeleteDialog,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // IMAGES SECTION - ADDED HERE
                Text(
                  'Product Images',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),

                // Existing Images
                if (_existingImages.isNotEmpty) ...[
                  Text(
                    'Existing Images:',
                    style: TextStyle(color: textColor, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ..._existingImages.asMap().entries.map((entry) {
                        final index = entry.key;
                        final imageUrl = entry.value;
                        return Stack(
                          alignment: Alignment.topRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                imageUrl,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey[800],
                                    child: const Icon(
                                      Icons.broken_image,
                                      color: Colors.white54,
                                    ),
                                  );
                                },
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _removeExistingImage(index),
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
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                // New Images
                Text(
                  'Add New Images:',
                  style: TextStyle(color: textColor, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ..._newImages.asMap().entries.map((entry) {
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
                            onTap: () => _removeNewImage(index),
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
                          size: 30,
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
                  validator: (v) => v == null || v.isEmpty ? 'Enter MRP' : null,
                  style: TextStyle(color: textColor),
                ),
                const SizedBox(height: 16),
                // Discount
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

                // Category Dropdown
                DropdownButtonFormField<String>(
                  dropdownColor: appTheme,
                  value: _categories.contains(_selectedCategory)
                      ? _selectedCategory
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  style: TextStyle(color: textColor),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value;
                      _selectedSubCategory = null;
                    });
                  },
                  validator: (v) => v == null ? 'Select a category' : null,
                ),
                const SizedBox(height: 16),

                // Subcategory Dropdown
                DropdownButtonFormField<String>(
                  dropdownColor: appTheme,
                  style: TextStyle(color: textColor),
                  value:
                      (_selectedCategory != null &&
                          _subCategories[_selectedCategory!]!.contains(
                            _selectedSubCategory,
                          ))
                      ? _selectedSubCategory
                      : null,
                  decoration: InputDecoration(
                    labelText:
                        '${widget.product.subCategory ?? "select sub category"}',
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
                  onChanged: (value) => setState(() => _selectedColor = value),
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
                        _selectedTag?.toLowerCase() == tag.toLowerCase();

                    return ChoiceChip(
                      label: Text(tag),
                      selected: selected,
                      onSelected: (val) {
                        setState(() {
                          _selectedTag = val ? tag : null;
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
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Enter description' : null,
                  style: TextStyle(color: textColor),
                ),
                const SizedBox(height: 30),

                // Update Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isUploading ? null : _updateProduct,
                    icon: Icon(Icons.save, color: black),
                    label: Text(
                      isUploading ? "Updating..." : 'Update Product',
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
    );
  }
}
