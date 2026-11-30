import 'package:flutter/material.dart';
import 'package:nevara_emp/models/inventory_item.dart';
import 'package:nevara_emp/models/inventory_repository.dart';
import 'package:nevara_emp/models/user_session.dart';
import 'package:nevara_emp/pages/inventory_page.dart';

/// Screen presenting the store inventory management module.
///
/// This screen owns the search state, the active category and the repository
/// listener. [InventoryPage] receives the filtered data and reports every user
/// action back through callbacks.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  static const Color darkSurface = Color(0xFF1B1F27);
  static const Color darkCardColor = Color(0xFF21252E);
  static const Color darkBorderColor = Color(0xFF323744);
  static const Color primaryTextColor = Color(0xFFF1F5F9);
  static const Color secondaryTextColor = Color(0xFF94A3B8);
  static const Color activeGreen = Color(0xFF81C784);
  static const Color emeraldBrand = Color(0xFF0F8478);
  static const Color dangerCoral = Color(0xFFFF8A80);

  String _searchQuery = '';
  String _selectedCategory = 'Todas';

  final InventoryRepository _repository = InventoryRepository.instance;

  @override
  void initState() {
    super.initState();
    _repository.addListener(_onRepositoryUpdated);
    // Pedir inventario a Supabase esperando el Future al iniciar la pantalla
    _repository.fetchInventory();
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepositoryUpdated);
    super.dispose();
  }

  void _onRepositoryUpdated() {
    if (mounted) {
      setState(() {});
    }
  }

  List<InventoryItem> get _filteredItems {
    return _repository.items.where((item) {
      final matchesSearch =
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              item.barcode.contains(_searchQuery);
      final matchesCategory =
          _selectedCategory == 'Todas' || item.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  Future<void> _handleSellUnit(InventoryItem item) async {
    final success = await _repository.decrementUnit(item.id);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Venta registrada: -1 ${item.unit} de ${item.name}'),
          backgroundColor: darkSurface,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'No hay existencias disponibles para vender "${item.name}".'),
          backgroundColor: dangerCoral,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleAddUnit(InventoryItem item) async {
    await _repository.incrementUnit(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Existencia agregada: +1 ${item.unit} a ${item.name}'),
        backgroundColor: darkSurface,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Opens the formal inventory adjustment flow per spec F-01:
  /// Specifies addition/withdrawal, quantity, and validates employee identity via nickname and password.
  void _showAdjustStockDialog(InventoryItem item, {bool initialIsAddition = true}) {
    bool isAddition = initialIsAddition;
    final qtyController = TextEditingController(text: '1');
    final nicknameController =
        TextEditingController(text: UserSession.currentUsername);
    final passwordController =
        TextEditingController(text: UserSession.currentPassword);
    bool obscurePassword = true;
    bool isSubmitting = false;
    String? errorMessage;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              backgroundColor: darkSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: darkBorderColor),
              ),
              title: const Row(
                children: [
                  Icon(Icons.tune_rounded, color: activeGreen),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Modificar inventario',
                      style: TextStyle(
                        color: primaryTextColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Product Summary Header
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: darkCardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: darkBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              color: primaryTextColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Código: ${item.barcode} | Categoría: ${item.category}',
                            style: const TextStyle(
                              color: secondaryTextColor,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Text(
                                'Existencia disponible actual: ',
                                style: TextStyle(
                                    color: secondaryTextColor, fontSize: 12),
                              ),
                              Text(
                                '${item.totalAvailable} ${item.unit}',
                                style: TextStyle(
                                  color: item.totalAvailable > 0
                                      ? activeGreen
                                      : dangerCoral,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Selector: Agregar o Retirar
                    const Text(
                      'Operación de ajuste:',
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setDialogState(() {
                                isAddition = true;
                                errorMessage = null;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isAddition
                                    ? emeraldBrand.withValues(alpha: 0.25)
                                    : darkCardColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isAddition
                                      ? activeGreen
                                      : darkBorderColor,
                                  width: isAddition ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add,
                                      size: 16,
                                      color: isAddition
                                          ? activeGreen
                                          : secondaryTextColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Agregar',
                                    style: TextStyle(
                                      color: isAddition
                                          ? activeGreen
                                          : secondaryTextColor,
                                      fontWeight: isAddition
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setDialogState(() {
                                isAddition = false;
                                errorMessage = null;
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: !isAddition
                                    ? dangerCoral.withValues(alpha: 0.2)
                                    : darkCardColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: !isAddition
                                      ? dangerCoral
                                      : darkBorderColor,
                                  width: !isAddition ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.remove,
                                      size: 16,
                                      color: !isAddition
                                          ? dangerCoral
                                          : secondaryTextColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Retirar',
                                    style: TextStyle(
                                      color: !isAddition
                                          ? dangerCoral
                                          : secondaryTextColor,
                                      fontWeight: !isAddition
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Cantidad
                    TextField(
                      controller: qtyController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: primaryTextColor),
                      decoration: InputDecoration(
                        labelText:
                            'Cantidad a ${isAddition ? "agregar" : "retirar"} (${item.unit})',
                        labelStyle: const TextStyle(
                            color: secondaryTextColor, fontSize: 13),
                        hintText: 'ej. 5',
                        hintStyle: const TextStyle(color: Color(0xFF64748B)),
                        prefixIcon: Icon(
                          isAddition
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          color: isAddition ? activeGreen : dangerCoral,
                          size: 18,
                        ),
                        filled: true,
                        fillColor: darkCardColor,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: darkBorderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: isAddition ? activeGreen : dangerCoral),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Verificación de Identidad del Empleado (Nickname y Contraseña)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: darkBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.security_rounded,
                                  size: 16, color: activeGreen),
                              SizedBox(width: 6),
                              Text(
                                'Verificación de Identidad (Empleado)',
                                style: TextStyle(
                                  color: primaryTextColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Ingrese su nickname y contraseña para confirmar que es un empleado autorizado:',
                            style: TextStyle(
                                color: secondaryTextColor, fontSize: 11),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: nicknameController,
                            style: const TextStyle(
                                color: primaryTextColor, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Nickname del empleado',
                              labelStyle: const TextStyle(
                                  color: secondaryTextColor, fontSize: 12),
                              prefixIcon: const Icon(Icons.person_outline,
                                  size: 18, color: secondaryTextColor),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: darkBorderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: activeGreen),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: passwordController,
                            obscureText: obscurePassword,
                            style: const TextStyle(
                                color: primaryTextColor, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Contraseña de confirmación',
                              labelStyle: const TextStyle(
                                  color: secondaryTextColor, fontSize: 12),
                              prefixIcon: const Icon(Icons.lock_outline,
                                  size: 18, color: secondaryTextColor),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 18,
                                  color: secondaryTextColor,
                                ),
                                onPressed: () {
                                  setDialogState(() {
                                    obscurePassword = !obscurePassword;
                                  });
                                },
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: darkBorderColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: activeGreen),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (errorMessage != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: dangerCoral.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: dangerCoral.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                size: 16, color: dangerCoral),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                errorMessage!,
                                style: const TextStyle(
                                    color: dangerCoral, fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancelar',
                      style: TextStyle(color: secondaryTextColor)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final qtyText = qtyController.text.trim();
                          final qty = int.tryParse(qtyText);
                          if (qty == null || qty <= 0) {
                            setDialogState(() {
                              errorMessage =
                                  'Ingrese una cantidad válida mayor a cero.';
                            });
                            return;
                          }

                          if (!isAddition && qty > item.totalAvailable) {
                            setDialogState(() {
                              errorMessage =
                                  'La cantidad a retirar ($qty) supera la existencia disponible (${item.totalAvailable} ${item.unit}). No se permite existencia negativa.';
                            });
                            return;
                          }

                          final nickname = nicknameController.text.trim();
                          final password = passwordController.text.trim();

                          if (nickname.isEmpty || password.isEmpty) {
                            setDialogState(() {
                              errorMessage =
                                  'Debe ingresar el nickname y contraseña para autorizar el ajuste.';
                            });
                            return;
                          }

                          final isValid = UserSession.validateNicknameCredentials(
                              nickname, password);
                          if (!isValid) {
                            setDialogState(() {
                              errorMessage =
                                  'Credenciales incorrectas. Verifique el nickname y la contraseña del empleado en sesión.';
                            });
                            return;
                          }

                          final navigator = Navigator.of(ctx);
                          final messenger = ScaffoldMessenger.of(context);

                          setDialogState(() {
                            isSubmitting = true;
                            errorMessage = null;
                          });

                          // Pedir y esperar actualización en Supabase (Future)
                          final success = await _repository.adjustStock(
                            id: item.id,
                            quantity: qty,
                            isAddition: isAddition,
                          );

                          if (!success) {
                            setDialogState(() {
                              isSubmitting = false;
                              errorMessage =
                                  'No fue posible aplicar el ajuste de inventario.';
                            });
                            return;
                          }

                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                isAddition
                                    ? 'Ajuste aplicado: +$qty ${item.unit} agregadas a "${item.name}".'
                                    : 'Ajuste aplicado: -$qty ${item.unit} retiradas de "${item.name}".',
                              ),
                              backgroundColor: emeraldBrand,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: emeraldBrand,
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Confirmar Ajuste'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InventoryPage(
      filteredItems: _filteredItems,
      selectedCategory: _selectedCategory,
      onSearchChanged: _onSearchChanged,
      onCategorySelected: _onCategorySelected,
      onSellUnit: _handleSellUnit,
      onAddUnit: _handleAddUnit,
      onAdjustStock: _showAdjustStockDialog,
    );
  }
}
