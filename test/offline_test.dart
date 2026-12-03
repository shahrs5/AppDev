import 'package:flutter_test/flutter_test.dart';
import 'package:offline_storage/api_service.dart';
import 'package:offline_storage/database_helper.dart';
import 'package:offline_storage/product.dart';
import 'package:offline_storage/product_bloc.dart';
import 'package:offline_storage/product_event.dart';

Product p(int id, String cat) => Product(
    id: id, title: 'Item $id', description: '', price: 9.99,
    category: cat, image: '', rating: 4);

class FakeApi extends ApiService {
  List<Product>? data; // null = offline
  @override
  Future<List<Product>> fetchAllProducts() async =>
      data ?? (throw Exception('offline'));
}

class FakeDb extends DatabaseHelper {
  List<Product> rows = [];
  @override
  Future<void> cacheProducts(List<Product> products) async => rows = products;
  @override
  Future<List<Product>> getCachedProducts() async => rows;
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('online: fetches, caches, shows fresh data', () async {
    final api = FakeApi()..data = [p(1, 'a'), p(2, 'b')];
    final db = FakeDb();
    final bloc = ProductBloc(api, db)..add(LoadProducts());
    await settle();
    expect(db.rows.length, 2);
    expect(bloc.state.visibleProducts.length, 2);
    expect(bloc.state.categories, ['a', 'b']);
    await bloc.close();
  });

  test('offline with a cache: shows cached products, no error', () async {
    final db = FakeDb()..rows = [p(1, 'a'), p(2, 'b'), p(3, 'b')];
    final bloc = ProductBloc(FakeApi(), db)..add(LoadProducts());
    await settle();
    expect(bloc.state.loading, isFalse);
    expect(bloc.state.error, isNull);
    expect(bloc.state.allProducts.length, 3);
    bloc.add(FilterByCategory('b'));
    await settle();
    expect(bloc.state.visibleProducts.length, 2);
    await bloc.close();
  });

  test('offline and nothing cached: shows an error', () async {
    final bloc = ProductBloc(FakeApi(), FakeDb())..add(LoadProducts());
    await settle();
    expect(bloc.state.error, isNotNull);
    await bloc.close();
  });

  test('fresh data keeps the chosen category applied', () async {
    final api = FakeApi();
    final db = FakeDb()..rows = [p(1, 'a'), p(2, 'b')];
    final bloc = ProductBloc(api, db);
    bloc.add(FilterByCategory('b'));
    await settle();
    api.data = [p(1, 'a'), p(2, 'b'), p(3, 'b')];
    bloc.add(LoadProducts());
    await settle();
    expect(bloc.state.visibleProducts.map((x) => x.id), [2, 3]);
    await bloc.close();
  });
}
