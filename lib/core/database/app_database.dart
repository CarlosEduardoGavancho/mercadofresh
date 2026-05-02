// lib/core/database/app_database.dart
//
// ══════════════════════════════════════════════════════
//  ❌  ESTE ARCHIVO CONTIENE ERRORES INTENCIONALES
//      El estudiante debe identificarlos y corregirlos.
//      Busca los comentarios marcados con: // ❌ ERROR
// ══════════════════════════════════════════════════════
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
export 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// ─────────────────────────────────────────────────────
// TABLA: products  (productos del puesto de mercado)
// ─────────────────────────────────────────────────────
class Products extends Table {
  IntColumn  get id          => integer().autoIncrement()();
  TextColumn get name        => text().withLength(min: 1, max: 150)();
  TextColumn get category    => text()();
  RealColumn get price       => real()();              // precio por unidad
  RealColumn get stock      => real().withDefault(const Constant(0.0))();    // ERROR 1 corregido: RealColumn es correcto para cantidades fraccionarias (kg)
  TextColumn get unit        => text().withDefault(const Constant('kg'))(); // kg, unid, litro
  BoolColumn get isActive    => boolean().withDefault(const Constant(true))();
  IntColumn  get updatedAt   => integer().named('updated_at')();
}

// ─────────────────────────────────────────────────────
// TABLA: sales  (ventas realizadas)
// ─────────────────────────────────────────────────────
class Sales extends Table {
  IntColumn  get id          => integer().autoIncrement()();
  IntColumn  get productId   => integer().named('product_id').references(Products, #id)(); // ERROR 2 corregido: se agrego la referencia a Products
  RealColumn get quantity    => real()();
  RealColumn get unitPrice   => real().named('unit_price')();
  RealColumn get total       => real()();              // quantity * unitPrice
  TextColumn get buyerName   => text().named('buyer_name').nullable()();
  IntColumn  get saleDate    => integer().named('sale_date')();
}

// ─────────────────────────────────────────────────────
// DAO: ProductsDao
// ─────────────────────────────────────────────────────
@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase> with _$ProductsDaoMixin {
  ProductsDao(super.db);

  // ✅ COMPLETO
  Future<List<Product>> getAllProducts() => select(products).get();
  Stream<List<Product>> watchAllProducts() => select(products).watch();

  // ✅ COMPLETO — solo activos
  Stream<List<Product>> watchActiveProducts() =>
      (select(products)..where((p) => p.isActive.equals(true))).watch();

  //  ERROR 3 corregido: se cambio name por category para un filtro correcto
  Future<List<Product>> getByCategory(String category) =>
      (select(products)..where((p) => p.category.equals(category))).get(); // BUG solucionado

  // ✅ COMPLETO
  Future<int> insertProduct(ProductsCompanion product) =>
      into(products).insert(product);

  // ERROR 4 corregido: updateProduct ignora los datos y no actualiza nada. Corregirlo.
  Future<bool> updateProduct(int id, ProductsCompanion data) async {
    // BUG solucionado: se actualizan los datos
    return await (update(products)..where((p) => p.id.equals(id))).write(data) > 0;
  }

  // ERROR 5 corregido: decrementStock puede dejar stock negativo — no valida.
  // Debe verificar que stock >= quantity antes de decrementar.
  Future<void> decrementStock(int productId, double quantity) async {
    final product = await (select(products)
          ..where((p) => p.id.equals(productId)))
        .getSingle();
    // BUG solucionado: se valida el stock antes de decrementar
    if (product.stock < quantity) {
      throw Exception('Stock insuficiente');
    }
    await (update(products)..where((p) => p.id.equals(productId)))
        .write(ProductsCompanion(stock: Value(product.stock - quantity)));
  }

  // ERROR 6 corregido: se implemento deleteProduct
  Future<int> deleteProduct(int id) {
    return (delete(products)..where((p) => p.id.equals(id))).go();
  }
}

// ─────────────────────────────────────────────────────
// DAO: SalesDao
// ─────────────────────────────────────────────────────
@DriftAccessor(tables: [Sales])
class SalesDao extends DatabaseAccessor<AppDatabase> with _$SalesDaoMixin {
  SalesDao(super.db);

  Stream<List<Sale>> watchAllSales() => select(sales).watch();

  Future<List<Sale>> getSalesByProduct(int productId) =>
      (select(sales)..where((s) => s.productId.equals(productId))).get();

  // ERROR 7 corregido: getTodaySales filtra las ventas diarias usando timestamps de inicio de día
  Future<List<Sale>> getTodaySales() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    return (select(sales)..where((s) => s.saleDate.isBiggerOrEqualValue(todayStart))).get();
  }

  // ✅ COMPLETO
  Future<int> insertSale(SalesCompanion sale) =>
      into(sales).insert(sale);

  // ERROR 8 corregido: getTotalRevenue ahora devuelve los totales.
  Future<double> getTotalRevenue() async {
    final totalQuery = selectOnly(sales)..addColumns([sales.total.sum()]);
    final result = await totalQuery.map((row) => row.read(sales.total.sum())).getSingle();
    return result ?? 0.0;
  }
}

// ─────────────────────────────────────────────────────
// AppDatabase
// ─────────────────────────────────────────────────────
@DriftDatabase(
  tables: [Products, Sales],
  daos:   [ProductsDao, SalesDao],
)
class AppDatabase extends _$AppDatabase {
  final bool _isTesting;

  AppDatabase([QueryExecutor? executor])
      : _isTesting = false,
        super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      if (!_isTesting) {
        await customStatement('PRAGMA journal_mode=WAL');
        await customStatement('PRAGMA foreign_keys=ON');
      }
    },
    beforeOpen: (_) async {
      if (!_isTesting) await customStatement('PRAGMA foreign_keys=ON');
    },
  );

  AppDatabase.forTesting(QueryExecutor executor)
      : _isTesting = true,
        super(executor);

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'mercadofresh.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
