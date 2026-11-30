import 'package:flutter/foundation.dart';
import 'package:nevara_emp/models/inventory_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository managing store inventory items with Supabase integration (Future: pedir y esperar).
class InventoryRepository extends ChangeNotifier {
  static final InventoryRepository instance = InventoryRepository._internal();

  factory InventoryRepository() => instance;

  InventoryRepository._internal();

  bool isLoading = false;
  String? lastError;

  List<InventoryItem> _items = [
    const InventoryItem(
      id: 'PROD-001',
      name: 'Manzana Royal Gala',
      barcode: '7701234567891',
      category: 'Frutas y Verduras',
      unit: 'kg',
      totalAvailable: 85,
      inWarehouse: 50,
      onDisplay: 35,
    ),
    const InventoryItem(
      id: 'PROD-002',
      name: 'Leche Entera 1L',
      barcode: '7709876543210',
      category: 'Lácteos',
      unit: 'un',
      totalAvailable: 120,
      inWarehouse: 80,
      onDisplay: 40,
    ),
    const InventoryItem(
      id: 'PROD-003',
      name: 'Tomate Chonto',
      barcode: '7705432167894',
      category: 'Frutas y Verduras',
      unit: 'kg',
      totalAvailable: 32,
      inWarehouse: 12,
      onDisplay: 20,
      needsRestock: true,
    ),
    const InventoryItem(
      id: 'PROD-004',
      name: 'Pechuga de Pollo Fresca',
      barcode: '7706549873215',
      category: 'Carnes',
      unit: 'kg',
      totalAvailable: 45,
      inWarehouse: 25,
      onDisplay: 20,
    ),
    const InventoryItem(
      id: 'PROD-005',
      name: 'Arroz Blanco Especial 1kg',
      barcode: '7703216549872',
      category: 'Granos y Abarrotes',
      unit: 'un',
      totalAvailable: 210,
      inWarehouse: 150,
      onDisplay: 60,
    ),
    const InventoryItem(
      id: 'PROD-006',
      name: 'Queso Campesino 500g',
      barcode: '7708529631478',
      category: 'Lácteos',
      unit: 'un',
      totalAvailable: 18,
      inWarehouse: 6,
      onDisplay: 12,
      needsRestock: true,
    ),
  ];

  List<InventoryItem> get items => List.unmodifiable(_items);

  /// Asynchronously loads inventory from Supabase (Future: pedir y esperar).
  /// Falls back to local memory if table does not exist or connection fails.
  Future<void> fetchInventory() async {
    isLoading = true;
    lastError = null;
    notifyListeners();

    try {
      // 1. Pedir a Supabase y esperar la respuesta
      final data = await Supabase.instance.client
          .from('inventario')
          .select()
          .order('id');

      if (data.isNotEmpty) {
        _items = data.map((row) => InventoryItem.fromMap(row)).toList();
      }
    } on PostgrestException catch (e) {
      lastError = 'Supabase (${e.code}): ${e.message}';
    } catch (e) {
      lastError = 'Error de conexión: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Adjusts stock for a product by adding or withdrawing [quantity] units.
  /// Uses Future: updates remote Supabase database and syncs local state.
  Future<bool> adjustStock({
    required String id,
    required int quantity,
    required bool isAddition,
  }) async {
    if (quantity <= 0) return false;
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    final current = _items[index];
    if (!isAddition && quantity > current.totalAvailable) {
      return false;
    }

    int newWarehouse = current.inWarehouse;
    int newDisplay = current.onDisplay;

    if (isAddition) {
      newWarehouse += quantity;
    } else {
      int remaining = quantity;
      if (newDisplay >= remaining) {
        newDisplay -= remaining;
        remaining = 0;
      } else {
        remaining -= newDisplay;
        newDisplay = 0;
        newWarehouse -= remaining;
        if (newWarehouse < 0) newWarehouse = 0;
      }
    }

    final newTotal = newWarehouse + newDisplay;
    final needsRestock = newTotal <= 20;

    // Intenta persistir en Supabase esperando la promesa
    try {
      await Supabase.instance.client.from('inventario').update({
        'total_disponible': newTotal,
        'en_bodega': newWarehouse,
        'en_exhibicion': newDisplay,
        'necesita_reabastecer': needsRestock,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (e) {
      // Si la tabla no existe en Supabase o falla red, registramos aviso pero actualizamos local
      lastError = 'No se pudo sincronizar con Supabase: $e';
    }

    _items[index] = current.copyWith(
      onDisplay: newDisplay,
      inWarehouse: newWarehouse,
      totalAvailable: newTotal,
      needsRestock: needsRestock,
    );

    notifyListeners();
    return true;
  }

  /// Decrements stock by 1 unit to manage sales.
  Future<bool> decrementUnit(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    final current = _items[index];
    if (current.totalAvailable <= 0) return false;

    int newDisplay = current.onDisplay;
    int newWarehouse = current.inWarehouse;

    if (newDisplay > 0) {
      newDisplay -= 1;
    } else if (newWarehouse > 0) {
      newWarehouse -= 1;
    }

    final newTotal = newDisplay + newWarehouse;
    final needsRestock = newTotal <= 20;

    try {
      await Supabase.instance.client.from('inventario').update({
        'total_disponible': newTotal,
        'en_bodega': newWarehouse,
        'en_exhibicion': newDisplay,
        'necesita_reabastecer': needsRestock,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (_) {}

    _items[index] = current.copyWith(
      onDisplay: newDisplay,
      inWarehouse: newWarehouse,
      totalAvailable: newTotal,
      needsRestock: needsRestock,
    );

    notifyListeners();
    return true;
  }

  /// Increments stock by 1 unit.
  Future<void> incrementUnit(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final current = _items[index];
    final newDisplay = current.onDisplay + 1;
    final newTotal = newDisplay + current.inWarehouse;
    final needsRestock = newTotal <= 20;

    try {
      await Supabase.instance.client.from('inventario').update({
        'total_disponible': newTotal,
        'en_exhibicion': newDisplay,
        'necesita_reabastecer': needsRestock,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);
    } catch (_) {}

    _items[index] = current.copyWith(
      onDisplay: newDisplay,
      totalAvailable: newTotal,
      needsRestock: needsRestock,
    );

    notifyListeners();
  }

  /// Adds stock from admission / receipt of merchandise.
  void addStockFromAdmission({
    required String name,
    required int quantity,
    required String unit,
    required String category,
  }) {
    final index = _items.indexWhere(
      (item) => item.name.trim().toLowerCase() == name.trim().toLowerCase(),
    );

    if (index != -1) {
      final current = _items[index];
      final newWarehouse = current.inWarehouse + quantity;
      final newTotal = newWarehouse + current.onDisplay;
      _items[index] = current.copyWith(
        inWarehouse: newWarehouse,
        totalAvailable: newTotal,
        needsRestock: newTotal <= 20,
      );

      try {
        Supabase.instance.client.from('inventario').update({
          'total_disponible': newTotal,
          'en_bodega': newWarehouse,
          'necesita_reabastecer': newTotal <= 20,
        }).eq('id', current.id);
      } catch (_) {}
    } else {
      final newId = 'PROD-00${_items.length + 1}';
      final newItem = InventoryItem(
        id: newId,
        name: name,
        barcode: '770${DateTime.now().millisecondsSinceEpoch.toString().substring(3, 13)}',
        category: category,
        unit: unit,
        totalAvailable: quantity,
        inWarehouse: quantity,
        onDisplay: 0,
        needsRestock: false,
      );
      _items.insert(0, newItem);

      try {
        Supabase.instance.client.from('inventario').insert(newItem.toMap());
      } catch (_) {}
    }
    notifyListeners();
  }
}
