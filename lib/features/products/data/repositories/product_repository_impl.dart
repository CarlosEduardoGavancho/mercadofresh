// lib/features/products/data/repositories/product_repository_impl.dart
//
// ⚠️  IMPLEMENTACIÓN INCOMPLETA — completar los TO DO
//
import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductsDao _dao;
  ProductRepositoryImpl(this._dao);

  @override
  Stream<List<ProductEntity>> watchAllProducts() =>
      _dao.watchAllProducts().map((r) => r.map(ProductModel.fromDrift).toList());

  @override
  Stream<List<ProductEntity>> watchActiveProducts() =>
      _dao.watchActiveProducts().map((r) => r.map(ProductModel.fromDrift).toList());

  @override
  Future<Either<Failure, ProductEntity>> addProduct({
    required String name, required String category,
    required double price, required double stock, required String unit,
  }) async {
    // TO DO F: Validar: name no vacío, price > 0, stock >= 0.
    //         Si falla: Left(ValidationFailure('...'))
    //         Si ok: insertar con _dao.insertProduct(...) y retornar Right(ProductModel.fromDrift(...))
    if (name.isEmpty) return Left(ValidationFailure('El nombre no puede estar vacío'));
    if (price <= 0)   return Left(ValidationFailure('El precio debe ser mayor a 0'));
    if (stock < 0)    return Left(ValidationFailure('El stock no puede ser negativo'));
    try {
      final id = await _dao.insertProduct(ProductsCompanion.insert(
        name: name, category: category, price: price,
        stock: Value(stock), unit: Value(unit),
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ));
      final all = await _dao.getAllProducts();
      return Right(ProductModel.fromDrift(all.firstWhere((p) => p.id == id)));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProduct(int id, {
    String? name, String? category, double? price, double? stock, String? unit,
  }) async {
    // TO DO G: Llamar _dao.updateProduct(id, ProductsCompanion(...))
    //         Retornar Right(null) o Left(DatabaseFailure)
    try {
      await _dao.updateProduct(id, ProductsCompanion(
        name:     name     != null ? Value(name)     : const Value.absent(),
        category: category != null ? Value(category) : const Value.absent(),
        price:    price    != null ? Value(price)    : const Value.absent(),
        stock:    stock    != null ? Value(stock)    : const Value.absent(),
        unit:     unit     != null ? Value(unit)     : const Value.absent(),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(int id) async {
    try {
      await _dao.deleteProduct(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}

class SaleRepositoryImpl implements SaleRepository {
  final SalesDao    _salesDao;
  final ProductsDao _productsDao;
  SaleRepositoryImpl(this._salesDao, this._productsDao);

  @override
  Stream<List<SaleEntity>> watchAllSales() =>
      _salesDao.watchAllSales().map((r) => r.map(SaleModel.fromDrift).toList());

  @override
  Future<Either<Failure, SaleEntity>> registerSale({
    required int productId,
    required double quantity,
    required double unitPrice,
    String? buyerName,
  }) async {
    // TO DO H: 1. Obtener el producto; si stock < quantity retornar Left(StockFailure('Stock insuficiente'))
    //         2. Calcular total = quantity * unitPrice
    //         3. Insertar la venta con _salesDao.insertSale(...)
    //         4. Decrementar stock: _productsDao.decrementStock(productId, quantity)
    //         5. Retornar Right(SaleModel.fromDrift(nueva venta))
    try {
      // 1. Verificar stock
      final all = await _productsDao.getAllProducts();
      final row = all.firstWhere((p) => p.id == productId,
          orElse: () => throw Exception('Producto no encontrado'));
      if (row.stock < quantity) return Left(StockFailure('Stock insuficiente'));
      // 2. Calcular total
      final total = quantity * unitPrice;
      // 3. Insertar venta
      final saleId = await _salesDao.insertSale(SalesCompanion.insert(
        productId: productId,
        quantity:  quantity,
        unitPrice: unitPrice,
        total:     total,
        buyerName: buyerName != null ? Value(buyerName) : const Value.absent(),
        saleDate:  DateTime.now().millisecondsSinceEpoch,
      ));
      // 4. Decrementar stock
      await _productsDao.decrementStock(productId, quantity);
      // 5. Retornar venta insertada
      final sales = await _salesDao.watchAllSales().first;
      return Right(SaleModel.fromDrift(sales.firstWhere((s) => s.id == saleId)));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getTotalRevenue() async {
    try {
      final total = await _salesDao.getTotalRevenue();
      return Right(total);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
