import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'favorites_cubit.dart';
import 'favorites_screen.dart';
import 'product.dart';
import 'product_bloc.dart';
import 'product_detail_screen.dart';
import 'product_event.dart';
import 'product_state.dart';
import 'settings_service.dart';
import 'theme_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _settings = SettingsService();

  @override
  void initState() {
    super.initState();
    // Reopen on the category the user left it on (shared_preferences).
    // Products are already loading from main.dart, so no LoadProducts here.
    _settings.getLastCategory().then((cat) {
      if (cat != null && mounted) {
        context.read<ProductBloc>().add(FilterByCategory(cat));
      }
    });
  }

  void _selectCategory(String? category) {
    context.read<ProductBloc>().add(FilterByCategory(category));
    _settings.setLastCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Explorer'), actions: [
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, mode) => Row(children: [
            const Icon(Icons.dark_mode_outlined, size: 20),
            Switch(
              value: mode == ThemeMode.dark,
              onChanged: (value) =>
                  context.read<ThemeCubit>().setDark(value),
            ),
          ]),
        ),
        IconButton(
          icon: const Icon(Icons.favorite),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const FavoritesScreen())),
        ),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            decoration: const InputDecoration(
                hintText: 'Search products...', prefixIcon: Icon(Icons.search)),
            onChanged: (q) =>
                context.read<ProductBloc>().add(SearchProducts(q)),
          ),
        ),
        BlocBuilder<ProductBloc, ProductState>(
            builder: (context, state) {
          return SizedBox(
            height: 44,
            child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: state.selectedCategory == null,
                    onSelected: (_) => _selectCategory(null),
                  ),
                  ...state.categories.map((c) => Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: state.selectedCategory == c,
                          onSelected: (_) => _selectCategory(c),
                        ),
                      )),
                ]),
          );
        }),
        Expanded(
            child: BlocBuilder<ProductBloc, ProductState>(
                builder: (context, state) {
          if (state.loading) {
            return const Center(
                child: CircularProgressIndicator());
          }
          if (state.error != null) {
            return Center(child: Text(state.error!));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.62),
            itemCount: state.visibleProducts.length,
            itemBuilder: (context, i) =>
                _ProductCard(product: state.visibleProducts[i]),
          );
        })),
      ]),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  ProductDetailScreen(product: product))),
      child: Card(
          child: Column(children: [
        Expanded(
            child: Image.network(product.image,
                fit: BoxFit.contain)),
        Text(product.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('\$${product.price}'),
        BlocBuilder<FavoritesCubit, Set<int>>(
            builder: (context, favs) {
          final isFav = favs.contains(product.id);
          return IconButton(
            icon: Icon(
                isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Colors.red : null),
            onPressed: () =>
                context.read<FavoritesCubit>().toggle(product.id),
          );
        }),
      ])),
    );
  }
}
