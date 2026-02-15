import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../data/static_data.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  String _selectedCategory = 'all';
  String _searchQuery = '';
  String _selectedPriceRange = '';
  String _selectedRating = '';
  String _sortOption = 'Relevance';
  bool _isLoading = false;

  List<ProductModel> get products => _filteredProducts;
  List<ProductModel> get allProducts => _products;
  List<ProductModel> get trendingProducts => _products.where((p) => p.isTrending).toList();
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get selectedPriceRange => _selectedPriceRange;
  String get selectedRating => _selectedRating;
  String get sortOption => _sortOption;
  bool get isLoading => _isLoading;

  ProductProvider() {
    loadProducts();
  }

  void loadProducts() {
    _isLoading = true;
    notifyListeners();
    
    _products = StaticData.products;
    _filteredProducts = List.from(_products);
    
    _isLoading = false;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase().trim();
    _applyFilters();
  }

  void setPriceRange(String range) {
    _selectedPriceRange = range;
    _applyFilters();
  }

  void setRating(String rating) {
    _selectedRating = rating;
    _applyFilters();
  }

  void setSortOption(String option) {
    _sortOption = option;
    _applyFilters();
  }

  void clearFilters() {
    _selectedCategory = 'all';
    _searchQuery = '';
    _selectedPriceRange = '';
    _selectedRating = '';
    _sortOption = 'Relevance';
    _filteredProducts = List.from(_products);
    notifyListeners();
  }

  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      bool matchesCategory = _selectedCategory == 'all' || 
          product.category == _selectedCategory;
      
      bool matchesSearch = _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery) ||
          product.description.toLowerCase().contains(_searchQuery) ||
          product.tags.any((tag) => tag.toLowerCase().contains(_searchQuery));
      
      bool matchesPriceRange = _checkPriceRange(product.price);
      
      bool matchesRating = _checkRating(product.rating);
      
      return matchesCategory && matchesSearch && matchesPriceRange && matchesRating;
    }).toList();

    _applySorting();
    notifyListeners();
  }

  bool _checkPriceRange(double price) {
    if (_selectedPriceRange.isEmpty) return true;
    
    switch (_selectedPriceRange) {
      case 'Under \$50':
        return price < 50;
      case '\$50 - \$100':
        return price >= 50 && price <= 100;
      case '\$100 - \$200':
        return price >= 100 && price <= 200;
      case '\$200 - \$500':
        return price >= 200 && price <= 500;
      case 'Over \$500':
        return price > 500;
      default:
        return true;
    }
  }

  bool _checkRating(double rating) {
    if (_selectedRating.isEmpty || _selectedRating == 'All Ratings') return true;
    
    switch (_selectedRating) {
      case '4+ Stars':
        return rating >= 4.0;
      case '3+ Stars':
        return rating >= 3.0;
      case '2+ Stars':
        return rating >= 2.0;
      default:
        return true;
    }
  }

  void _applySorting() {
    switch (_sortOption) {
      case 'Price: Low to High':
        _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: High to Low':
        _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Rating':
        _filteredProducts.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Newest':
        _filteredProducts = _filteredProducts.reversed.toList();
        break;
      default:
        break;
    }
  }

  List<ProductModel> getRelatedProducts(ProductModel product) {
    return _products
        .where((p) => p.category == product.category && p.id != product.id)
        .take(6)
        .toList();
  }

  List<String> getSearchSuggestions(String query) {
    if (query.isEmpty) return [];
    
    final suggestions = <String>{};
    final lowerQuery = query.toLowerCase();
    
    for (var product in _products) {
      if (product.name.toLowerCase().contains(lowerQuery)) {
        suggestions.add(product.name);
      }
      for (var tag in product.tags) {
        if (tag.toLowerCase().contains(lowerQuery)) {
          suggestions.add(tag);
        }
      }
    }
    
    return suggestions.take(5).toList();
  }
}