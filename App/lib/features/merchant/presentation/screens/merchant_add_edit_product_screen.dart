import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/widgets/picked_image_preview.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/core/utils/catalog_subcategory_filter.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/catagories/data/services/category_api_service.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import '../providers/merchant_providers.dart';

class MerchantAddEditProductScreen extends ConsumerStatefulWidget {
  final ProductModel? editProduct;

  const MerchantAddEditProductScreen({super.key, this.editProduct});

  @override
  ConsumerState<MerchantAddEditProductScreen> createState() => _MerchantAddEditProductScreenState();
}

class _MerchantAddEditProductScreenState extends ConsumerState<MerchantAddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _oldPriceController;
  late TextEditingController _quantityController;

  String? _selectedCategoryTitle;
  String? _selectedSubcategory;
  String? _editCategoryTitle;
  String? _selectedStoreId;
  String? _selectedStoreName;

  List<CategoryModel> _categories = [];
  List<SubcategoryModel> _subcategories = [];
  bool _catalogLoading = true;
  bool _subsRefreshing = false;
  int _categoryPickerGeneration = 0;

  final List<XFile> _newImages = [];
  final List<String> _existingImageUrls = [];
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  static const String _otherSubcategoryLabel = 'Other';

  List<String> _subcategoryOptionsForTitle(
    String? categoryTitle, {
    String? preserveSelection,
  }) {
    return subcategoryTitlesForCategory(
      allSubs: _subcategories,
      selectedCategoryTitle: categoryTitle,
      otherLabel: _otherSubcategoryLabel,
      preserveSelection: preserveSelection,
    );
  }

  void _applyCategorySelection(
    String categoryTitle, {
    String? preserveSub,
  }) {
    final options = _subcategoryOptionsForTitle(
      categoryTitle,
      preserveSelection: preserveSub ?? _selectedSubcategory,
    );
    final current = (preserveSub ?? _selectedSubcategory)?.trim() ?? '';
    setState(() {
      _selectedCategoryTitle = categoryTitle;
      _selectedSubcategory = current.isNotEmpty &&
              options.any(
                (o) => normalizeCatalogKey(o) == normalizeCatalogKey(current),
              )
          ? (preserveSub ?? _selectedSubcategory)
          : options.first;
    });
  }

  Future<void> _loadCatalog({String? focusCategoryTitle}) async {
    final api = ref.read(categoryApiServiceProvider);
    setState(() {
      if (_categories.isEmpty) {
        _catalogLoading = true;
      } else {
        _subsRefreshing = true;
      }
    });

    final cats = await api.fetchCategories();
    final subs = await api.fetchSubcategories();

    if (!mounted) return;

    setState(() {
      _categories = cats;
      _subcategories = subs;
      _catalogLoading = false;
      _subsRefreshing = false;
    });

    ref.invalidate(categoriesProvider);
    ref.invalidate(subcategoriesProvider);

    final title = focusCategoryTitle ?? _editCategoryTitle;
    if (title != null && title.trim().isNotEmpty) {
      _applyCategorySelection(title.trim(), preserveSub: _selectedSubcategory);
    }
  }

  Future<void> _onCategoryChanged(String? categoryTitle) async {
    if (categoryTitle == null || categoryTitle.trim().isEmpty) return;

    setState(() {
      _selectedCategoryTitle = categoryTitle;
      _categoryPickerGeneration++;
      _subsRefreshing = true;
    });

    final api = ref.read(categoryApiServiceProvider);
    final subs = await api.fetchSubcategories();

    if (!mounted) return;

    setState(() {
      _subcategories = subs;
      _subsRefreshing = false;
    });

    _applyCategorySelection(categoryTitle);
  }

  String _resolvedSubcategoryForSave() {
    final options = _subcategoryOptionsForTitle(
      _selectedCategoryTitle,
      preserveSelection: _selectedSubcategory,
    );
    final current = _selectedSubcategory?.trim() ?? '';
    if (current.isNotEmpty &&
        options.any(
          (opt) => normalizeCatalogKey(opt) == normalizeCatalogKey(current),
        )) {
      return current;
    }
    return options.isNotEmpty ? options.first : _otherSubcategoryLabel;
  }

  @override
  void initState() {
    super.initState();
    final p = widget.editProduct;
    _titleController = TextEditingController(text: p?.title ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(text: p != null ? p.price.toString() : '');
    _oldPriceController = TextEditingController(text: (p?.oldPrice != null && p!.oldPrice! > 0) ? p.oldPrice.toString() : '');
    _quantityController = TextEditingController(text: p != null ? p.quantity.toString() : '10');

    if (p != null) {
      _editCategoryTitle = p.category;
      _selectedSubcategory = p.subcategory;
      _existingImageUrls.addAll(p.images);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCatalog();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _oldPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 85);
      if (picked.isNotEmpty) {
        setState(() {
          _newImages.addAll(picked);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking images: $e')),
        );
      }
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryTitle == null || _selectedCategoryTitle!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_existingImageUrls.isEmpty && _newImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least one product image'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = await TokenService.getUserId();
      final merchantApi = ref.read(merchantApiServiceProvider);

      // Upload new images if any
      List<Map<String, dynamic>> uploadedList = [];
      if (_newImages.isNotEmpty) {
        uploadedList = await merchantApi.uploadImages(_newImages);
      }

      // Merge with existing image URLs
      final List<Map<String, dynamic>> finalImages = [];
      for (var url in _existingImageUrls) {
        finalImages.add({'public_id': 'existing_${url.hashCode}', 'secure_url': url});
      }
      finalImages.addAll(uploadedList);

      final categoryTitle = _selectedCategoryTitle?.trim() ?? 'Cereals & Grains';

      final productData = <String, dynamic>{
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        if (_oldPriceController.text.trim().isNotEmpty)
          'oldPrice': double.tryParse(_oldPriceController.text.trim()) ?? 0.0,
        'quantity': int.tryParse(_quantityController.text.trim()) ?? 1,
        'category': categoryTitle,
        'subcategory': _resolvedSubcategoryForSave(),
        'images': finalImages,
        'postedByUserId': userId,
        if (_selectedStoreId != null) 'store': _selectedStoreId,
        'storeName': _selectedStoreName ?? 'Main Farm / Store',
      };

      if (widget.editProduct != null) {
        await merchantApi.updateProduct(widget.editProduct!.id, productData);
      } else {
        await merchantApi.createProduct(productData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.editProduct != null ? 'Product updated successfully!' : 'Product added successfully!'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save product: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editProduct != null;
    final storesAsync = ref.watch(merchantStoresProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF181712)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Edit Product' : 'Add New Product',
          style: GoogleFonts.fraunces(
            color: const Color(0xFF181712),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _isLoading ? null : _saveProduct,
          child: _isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                )
              : Text(
                  isEditing ? 'Save Changes' : 'Publish Product',
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Picker Section
              _buildSectionTitle('Product Photos'),
              const SizedBox(height: 8),
              _buildImageGrid(),
              const SizedBox(height: 24),

              // Basic Info Section
              _buildSectionTitle('General Information'),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _titleController,
                label: 'Product Title',
                hint: 'e.g. Organic Teff Grain (Grade A)',
                validator: (val) => val == null || val.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _descController,
                label: 'Description',
                hint: 'Describe your product, harvest date, quality...',
                maxLines: 4,
                validator: (val) => val == null || val.trim().isEmpty ? 'Description is required' : null,
              ),
              const SizedBox(height: 24),

              // Category & Store Selection
              _buildSectionTitle('Category & Store'),
              const SizedBox(height: 12),
              if (_catalogLoading)
                const LinearProgressIndicator(color: AppColors.primaryGreen)
              else if (_categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No categories loaded. Check connection and retry.',
                    style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 13),
                  ),
                )
              else
                Builder(
                  builder: (context) {
                    final categoryChosen = _selectedCategoryTitle != null &&
                        _selectedCategoryTitle!.trim().isNotEmpty;
                    final categoryDropdownValue = categoryChosen &&
                            _categories.any(
                              (c) => c.title == _selectedCategoryTitle,
                            )
                        ? _selectedCategoryTitle
                        : null;

                    final subOptions = categoryChosen
                        ? _subcategoryOptionsForTitle(
                            _selectedCategoryTitle,
                            preserveSelection: widget.editProduct != null
                                ? _selectedSubcategory
                                : null,
                          )
                        : <String>[];

                    final selectedSub = categoryChosen &&
                            _selectedSubcategory != null &&
                            subOptions.any(
                              (opt) =>
                                  normalizeCatalogKey(opt) ==
                                  normalizeCatalogKey(_selectedSubcategory),
                            )
                        ? _selectedSubcategory
                        : (categoryChosen && subOptions.isNotEmpty
                            ? subOptions.first
                            : null);

                    return Column(
                      children: [
                        DropdownButtonFormField<String>(
                          value: categoryDropdownValue,
                          decoration: _inputDecoration('Category'),
                          hint: Text(
                            'Select category',
                            style: GoogleFonts.inter(color: Colors.grey.shade500),
                          ),
                          items: _categories
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat.title,
                                  child: Text(cat.title),
                                ),
                              )
                              .toList(),
                          onChanged: _onCategoryChanged,
                        ),
                        const SizedBox(height: 14),
                        if (_subsRefreshing)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: LinearProgressIndicator(
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        DropdownButtonFormField<String>(
                          key: ValueKey<String>(
                            'sub_${_categoryPickerGeneration}_${_selectedCategoryTitle ?? 'none'}',
                          ),
                          value: selectedSub,
                          decoration: _inputDecoration(
                            categoryChosen
                                ? 'Subcategory under $_selectedCategoryTitle'
                                : 'Subcategory',
                            hint: categoryChosen
                                ? null
                                : 'Select a category first',
                          ),
                          items: subOptions
                              .map(
                                (name) => DropdownMenuItem(
                                  value: name,
                                  child: Text(name),
                                ),
                              )
                              .toList(),
                          onChanged: categoryChosen && !_subsRefreshing
                              ? (val) {
                                  setState(() => _selectedSubcategory = val);
                                }
                              : null,
                        ),
                        if (categoryChosen &&
                            subOptions.length <= 1 &&
                            !_subsRefreshing)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'No subcategories for this category in admin yet — use Other or add subs in admin.',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 14),
              storesAsync.when(
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
                data: (stores) {
                  if (stores.isEmpty) return const SizedBox();
                  if (_selectedStoreId == null) {
                    _selectedStoreId = stores.first.id;
                    _selectedStoreName = stores.first.storeName;
                  }
                  return DropdownButtonFormField<String>(
                    value: _selectedStoreId,
                    decoration: _inputDecoration('Select Store / Farm'),
                    items: stores.map((s) {
                      return DropdownMenuItem(value: s.id, child: Text(s.storeName));
                    }).toList(),
                    onChanged: (val) {
                      final found = stores.firstWhere((s) => s.id == val);
                      setState(() {
                        _selectedStoreId = val;
                        _selectedStoreName = found.storeName;
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 24),

              // Pricing & Inventory Section
              _buildSectionTitle('Pricing & Inventory'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _priceController,
                      label: 'Price (\$) / unit',
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _oldPriceController,
                      label: 'Original Price (\$) (opt)',
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _quantityController,
                label: 'Stock Quantity',
                hint: '10',
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  if (int.tryParse(val) == null) return 'Invalid';
                  return null;
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.fraunces(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF181712),
      ),
    );
  }

  Widget _buildImageGrid() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.3), style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_a_photo_outlined, color: AppColors.primaryGreen, size: 28),
                      const SizedBox(height: 4),
                      Text(
                        'Add Photos',
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryGreen),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Existing images
                      ..._existingImageUrls.map((url) {
                        return _buildImageThumbnail(
                          imageWidget: Image.network(url, fit: BoxFit.cover),
                          onRemove: () => setState(() => _existingImageUrls.remove(url)),
                        );
                      }),
                      // New picked local images
                      ..._newImages.map((file) {
                        return _buildImageThumbnail(
                          imageWidget: PickedImagePreview(file: file),
                          onRemove: () => setState(() => _newImages.remove(file)),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Upload up to 5 clear photos of your harvest or equipment.',
              style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageThumbnail({required Widget imageWidget, required VoidCallback onRemove}) {
    return Container(
      width: 90,
      height: 90,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Stack(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(13), child: SizedBox.expand(child: imageWidget)),
          Positioned(
            right: 4,
            top: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: _inputDecoration(label, hint: hint),
    );
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 14),
      hintStyle: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
