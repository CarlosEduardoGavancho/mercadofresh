// lib/features/products/domain/entities/product_entity.dart
//
// ⚠️  IMPLEMENTACIÓN INCOMPLETA — completar los métodos marcados con // TO DO
//
import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final int    id;
  final String name;
  final String category;
  final double price;
  final double stock;
  final String unit;       // 'kg', 'unid', 'litro'
  final bool   isActive;
  final DateTime updatedAt;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.unit,
    required this.isActive,
    required this.updatedAt,
  });

  // ── Reglas de negocio ──────────────────────────────

  // TO DO A: Retorna true si stock <= 5.0 (stock bajo, advertir al vendedor).
  bool get isLowStock => stock <= 5.0;

  // TO DO B: Retorna el stock con la unidad: "12 kg", "5 unid", "3 litro"
  String get stockLabel => '$stock $unit';

  // TO DO C: Retorna el precio formateado como "S/ 3.50"
  String get formattedPrice => 'S/ ${price.toStringAsFixed(2)}';

  // TO DO D: Retorna la categoría en mayúsculas con emoji:
  ///   "VERDURAS" → "🥦 VERDURAS"
  ///   "FRUTAS"   → "🍎 FRUTAS"
  ///   "CARNES"   → "🥩 CARNES"
  ///   Otros      → "📦 {CATEGORIA}"
  String get categoryDisplay {
    switch (category) {
      case 'VERDURAS': return '🥦 VERDURAS';
      case 'FRUTAS':   return '🍎 FRUTAS';
      case 'CARNES':   return '🥩 CARNES';
      default:         return '📦 $category';
    }
  }

  @override
  List<Object?> get props =>
      [id, name, category, price, stock, unit, isActive, updatedAt];
}

// ─────────────────────────────────────────────────────
// SaleEntity — entidad de venta
// ─────────────────────────────────────────────────────
class SaleEntity extends Equatable {
  final int    id;
  final int    productId;
  final double quantity;
  final double unitPrice;
  final double total;
  final String? buyerName;
  final DateTime saleDate;

  const SaleEntity({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.buyerName,
    required this.saleDate,
  });

  // ── Reglas de negocio ──────────────────────────────

  // TO DO E: Retorna true si el total de la venta supera S/ 100.
  bool get isLargeSale => total > 100;

  // TO DO F: Retorna el total formateado como "S/ 45.00"
  String get formattedTotal => 'S/ ${total.toStringAsFixed(2)}';

  @override
  List<Object?> get props =>
      [id, productId, quantity, unitPrice, total, buyerName, saleDate];
}
