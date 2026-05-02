// lib/features/products/presentation/controllers/products_controller.dart
//
// ⚠️  IMPLEMENTACIÓN PARCIAL — completar los TODO
//
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../../../core/di/injection_container.dart';

// ── Filtro por categoría ───────────────────────────────
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// ── Productos filtrados ────────────────────────────────
// TO DO I: Implementar filteredProductsProvider
//   Observar productsStreamProvider y selectedCategoryProvider.
//   Filtrar por categoría si no es null. Propagar loading/error.
final filteredProductsProvider = Provider<AsyncValue<List<ProductEntity>>>((ref) {
  final productsAsync = ref.watch(productsStreamProvider);
  final category      = ref.watch(selectedCategoryProvider);
  return productsAsync.whenData((products) {
    if (category == null) return products;
    return products.where((p) => p.category == category).toList();
  });
});

// ── Streams ───────────────────────────────────────────
final productsStreamProvider = StreamProvider<List<ProductEntity>>((ref) {
  return sl<ProductRepository>().watchAllProducts();
});

final salesStreamProvider = StreamProvider<List<SaleEntity>>((ref) {
  return sl<SaleRepository>().watchAllSales();
});

// ── Ingreso total del día ──────────────────────────────
// TO DO J: Implementar totalRevenueProvider (FutureProvider<double>)
//   Llamar sl<SaleRepository>().getTotalRevenue()
//   Retornar el valor o 0.0 si hay error.
final totalRevenueProvider = FutureProvider<double>((ref) async {
  final result = await sl<SaleRepository>().getTotalRevenue();
  return result.fold((_) => 0.0, (v) => v);
});

// ── Controller CRUD ───────────────────────────────────
class ProductsController extends AsyncNotifier<List<ProductEntity>> {
  @override
  Future<List<ProductEntity>> build() async {
    return await sl<ProductRepository>().watchAllProducts().first;
  }

  Future<void> addProduct({
    required String name, required String category,
    required double price, required double stock, required String unit,
  }) async {
    // TO DO K: Llamar sl<ProductRepository>().addProduct(...)
    //         Manejar Right/Left. Si Left: throw Exception(failure.message)
    final result = await sl<ProductRepository>().addProduct(
        name: name, category: category, price: price, stock: stock, unit: unit);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) => ref.invalidateSelf(),
    );
  }

  Future<void> deleteProduct(int id) async {
    // TO DO L: Llamar sl<ProductRepository>().deleteProduct(id). Manejar Right/Left.
    final result = await sl<ProductRepository>().deleteProduct(id);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) => ref.invalidateSelf(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
        () => sl<ProductRepository>().watchAllProducts().first);
  }
}

final productsControllerProvider =
    AsyncNotifierProvider<ProductsController, List<ProductEntity>>(
  ProductsController.new,
);

// ── Controller de ventas ──────────────────────────────
class SalesController extends AsyncNotifier<List<SaleEntity>> {
  @override
  Future<List<SaleEntity>> build() async {
    return await sl<SaleRepository>().watchAllSales().first;
  }

  // TO DO M: Implementar registerSale(int productId, double quantity, double unitPrice, String? buyer)
  //         Llamar sl<SaleRepository>().registerSale(...)
  //         Manejar Right/Left
  Future<void> registerSale(
      int productId, double quantity, double unitPrice, String? buyer) async {
    final result = await sl<SaleRepository>().registerSale(
        productId: productId, quantity: quantity,
        unitPrice: unitPrice, buyerName: buyer);
    result.fold(
      (failure) => throw Exception(failure.message),
      (_) => ref.invalidateSelf(),
    );
  }
}

final salesControllerProvider =
    AsyncNotifierProvider<SalesController, List<SaleEntity>>(
  SalesController.new,
);
