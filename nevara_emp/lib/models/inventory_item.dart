/// Model representing a product in store inventory according to the MER model.
class InventoryItem {
  final String id;
  final String name;
  final String barcode;
  final String category;
  final String unit;
  final int totalAvailable;
  final int inWarehouse;
  final int onDisplay;
  final bool needsRestock;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.barcode,
    required this.category,
    required this.unit,
    required this.totalAvailable,
    required this.inWarehouse,
    required this.onDisplay,
    this.needsRestock = false,
  });

  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id']?.toString() ?? '',
      name: map['nombre']?.toString() ?? map['name']?.toString() ?? '',
      barcode: map['codigo_barras']?.toString() ?? map['barcode']?.toString() ?? '',
      category: map['categoria']?.toString() ?? map['category']?.toString() ?? 'General',
      unit: map['unidad']?.toString() ?? map['unit']?.toString() ?? 'un',
      totalAvailable: int.tryParse(map['total_disponible']?.toString() ?? '') ??
          int.tryParse(map['totalAvailable']?.toString() ?? '') ??
          0,
      inWarehouse: int.tryParse(map['en_bodega']?.toString() ?? '') ??
          int.tryParse(map['inWarehouse']?.toString() ?? '') ??
          0,
      onDisplay: int.tryParse(map['en_exhibicion']?.toString() ?? '') ??
          int.tryParse(map['onDisplay']?.toString() ?? '') ??
          0,
      needsRestock: map['necesita_reabastecer'] == true ||
          map['needsRestock'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': name,
      'codigo_barras': barcode,
      'categoria': category,
      'unidad': unit,
      'total_disponible': totalAvailable,
      'en_bodega': inWarehouse,
      'en_exhibicion': onDisplay,
      'necesita_reabastecer': needsRestock,
    };
  }

  InventoryItem copyWith({
    String? id,
    String? name,
    String? barcode,
    String? category,
    String? unit,
    int? totalAvailable,
    int? inWarehouse,
    int? onDisplay,
    bool? needsRestock,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      totalAvailable: totalAvailable ?? this.totalAvailable,
      inWarehouse: inWarehouse ?? this.inWarehouse,
      onDisplay: onDisplay ?? this.onDisplay,
      needsRestock: needsRestock ?? this.needsRestock,
    );
  }
}
