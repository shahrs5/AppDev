import 'package:flutter_bloc/flutter_bloc.dart';
import 'api_service.dart';
import 'database_helper.dart';
import 'product.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ApiService _api;
  final DatabaseHelper _db;

  ProductBloc(this._api, this._db) : super(const ProductState()) {
    on<LoadProducts>(_onLoad);
    on<FilterByCategory>(_onFilter);
    on<SearchProducts>(_onSearch);
  }

  /// Step 3 — local storage first, network second.
  Future<void> _onLoad(LoadProducts e, Emitter<ProductState> emit) async {
    final cached = await _db.getCachedProducts();
    if (cached.isNotEmpty) {
      // Show what we already have straight away: no spinner.
      _emitProducts(emit, cached);
    } else {
      emit(state.copyWith(loading: true, error: null));
    }

    try {
      final fresh = await _api.fetchAllProducts();
      await _db.cacheProducts(fresh);
      _emitProducts(emit, fresh);
    } catch (_) {
      // Offline (or the API failed). Only an error if there was nothing
      // cached to fall back on.
      if (cached.isEmpty) {
        emit(state.copyWith(
            loading: false,
            error: 'No internet connection and nothing saved yet.'));
      }
    }
  }

  void _emitProducts(Emitter<ProductState> emit, List<Product> products) {
    // Categories come from the products themselves, so the chips work
    // offline too (no separate /categories call needed).
    final categories = products.map((p) => p.category).toSet().toList()
      ..sort();
    emit(state.copyWith(
      loading: false,
      error: null,
      allProducts: products,
      categories: categories,
      // Keep the current category + search applied when fresh data arrives.
      visibleProducts:
          _visible(products, state.selectedCategory, state.query),
    ));
  }

  void _onFilter(FilterByCategory e, Emitter<ProductState> emit) {
    emit(state.copyWith(
      selectedCategory: e.category,
      clearCategory: e.category == null,
      visibleProducts: _visible(state.allProducts, e.category, state.query),
    ));
  }

  void _onSearch(SearchProducts e, Emitter<ProductState> emit) {
    emit(state.copyWith(
      query: e.query,
      visibleProducts:
          _visible(state.allProducts, state.selectedCategory, e.query),
    ));
  }

  List<Product> _visible(
      List<Product> all, String? category, String query) {
    final q = query.toLowerCase();
    return all
        .where((p) => category == null || p.category == category)
        .where((p) => q.isEmpty || p.title.toLowerCase().contains(q))
        .toList();
  }
}
