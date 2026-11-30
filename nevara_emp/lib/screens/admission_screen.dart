import 'package:flutter/material.dart';
import 'package:nevara_emp/models/admission_shipment.dart';
import 'package:nevara_emp/models/inventory_repository.dart';
import 'package:nevara_emp/models/user_session.dart';
import 'package:nevara_emp/pages/admission_page.dart';

/// Screen presenting incoming merchandise deliveries (Admisión / Recepción de Mercancía).
///
/// Implements spec F-04:
/// - Consult scheduled deliveries (code, supplier, expected date/time, items, quantities).
/// - Single-employee concurrency: only one active admission channel at a time.
/// - Automatically binds the logged-in employee as receiver.
/// - Requires verifying nickname, email and password to complete reception.
/// - Allows releasing turn ("Cancelar / Liberar Turno") returning the delivery to available without completing.
/// - Registers receiver identity upon successful completion and increments stock.
class AdmissionScreen extends StatefulWidget {
  const AdmissionScreen({super.key});

  @override
  State<AdmissionScreen> createState() => _AdmissionScreenState();
}

class _AdmissionScreenState extends State<AdmissionScreen> {
  static const Color darkSurface = Color(0xFF1B1F27);
  static const Color darkCardColor = Color(0xFF21252E);
  static const Color darkBorderColor = Color(0xFF323744);
  static const Color primaryTextColor = Color(0xFFF1F5F9);
  static const Color secondaryTextColor = Color(0xFF94A3B8);
  static const Color activeGreen = Color(0xFF81C784);
  static const Color emeraldBrand = Color(0xFF0F8478);
  static const Color dangerCoral = Color(0xFFFF8A80);

  late List<AdmissionShipment> _shipments;

  String? _activeClaimantNickname;
  String? _activeClaimantEmail;
  String? _activeClaimantName;
  String? _activeShipmentId;

  static const List<AdmissionShipment> _initialShipments = [
    AdmissionShipment(
      id: 'REC-501',
      supplier: 'AgroFrescos del Valle S.A.',
      expectedDate: '08/11/2026 14:30',
      status: 'Pendiente',
      items: [
        AdmissionProduct(
          name: 'Aguacate Hass',
          quantity: 30,
          unit: 'kg',
          category: 'Frutas y Verduras',
        ),
        AdmissionProduct(
          name: 'Papaya Maradol',
          quantity: 25,
          unit: 'kg',
          category: 'Frutas y Verduras',
        ),
      ],
      observations:
          'Camión con refrigeración a 4°C. Revisión de empaques requerida.',
    ),
    AdmissionShipment(
      id: 'REC-502',
      supplier: 'Lácteos del Sur LTDA',
      expectedDate: '08/11/2026 16:00',
      status: 'Pendiente',
      items: [
        AdmissionProduct(
          name: 'Leche Entera 1L',
          quantity: 40,
          unit: 'un',
          category: 'Lácteos',
        ),
        AdmissionProduct(
          name: 'Queso Campesino 500g',
          quantity: 15,
          unit: 'un',
          category: 'Lácteos',
        ),
      ],
      observations: 'Entrega regular semanal con factura 9821.',
    ),
    AdmissionShipment(
      id: 'REC-500',
      supplier: 'Distribuidora Carnes del Campo',
      expectedDate: '07/11/2026 10:00',
      status: 'Completada',
      assignedEmployeeNickname: 'carlos.mendoza',
      assignedEmployeeEmail: 'carlos.mendoza@nevarafresh.com',
      assignedEmployeeName: 'Carlos Andrés Mendoza',
      items: [
        AdmissionProduct(
          name: 'Pechuga de Pollo Fresca',
          quantity: 20,
          unit: 'kg',
          category: 'Carnes',
        ),
      ],
      observations: 'Recepción completa sin anomalías.',
      completedAt: '07/11/2026 10:45',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _shipments = List<AdmissionShipment>.from(_initialShipments);
  }

  bool get _isLocked => _activeClaimantNickname != null;

  bool _isLockedByOther(String currentNickname) {
    if (!_isLocked) return false;
    return _activeClaimantNickname?.trim().toLowerCase() !=
        currentNickname.trim().toLowerCase();
  }

  /// Claims the admission lock for a specific shipment.
  /// Returns false if already locked by another employee.
  bool _claimAdmission({
    required String shipmentId,
    required String userNickname,
    required String userEmail,
    required String userName,
  }) {
    if (_isLockedByOther(userNickname)) {
      return false;
    }

    setState(() {
      _activeClaimantNickname = userNickname;
      _activeClaimantEmail = userEmail;
      _activeClaimantName = userName;
      _activeShipmentId = shipmentId;

      final index = _shipments.indexWhere((s) => s.id == shipmentId);
      if (index != -1) {
        _shipments[index] = _shipments[index].copyWith(
          status: 'En proceso',
          assignedEmployeeNickname: userNickname,
          assignedEmployeeEmail: userEmail,
          assignedEmployeeName: userName,
        );
      }
    });

    return true;
  }

  /// Cancels / releases the lock if the employee releases or cancels the reception.
  void _releaseClaim(String shipmentId) {
    if (_activeShipmentId != shipmentId) return;

    setState(() {
      _activeClaimantNickname = null;
      _activeClaimantEmail = null;
      _activeClaimantName = null;
      _activeShipmentId = null;

      final index = _shipments.indexWhere((s) => s.id == shipmentId);
      if (index != -1 && _shipments[index].status == 'En proceso') {
        _shipments[index] = _shipments[index].copyWith(
          status: 'Pendiente',
          clearAssignment: true,
        );
      }
    });
  }

  /// Completes the admission, increments inventory stock, and unlocks admission for others.
  bool _completeAdmission({
    required String shipmentId,
    required String userNickname,
    required String userEmail,
    required String userName,
    required String observations,
  }) {
    final index = _shipments.indexWhere((s) => s.id == shipmentId);
    if (index == -1) return false;

    final shipment = _shipments[index];

    // Add each received product into store inventory
    for (final prod in shipment.items) {
      InventoryRepository.instance.addStockFromAdmission(
        name: prod.name,
        quantity: prod.quantity,
        unit: prod.unit,
        category: prod.category,
      );
    }

    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final hour = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    final completedAtStr = '$day/$month/${now.year} $hour:$min';

    setState(() {
      _shipments[index] = shipment.copyWith(
        status: 'Completada',
        assignedEmployeeNickname: userNickname,
        assignedEmployeeEmail: userEmail,
        assignedEmployeeName: userName,
        observations:
            observations.isNotEmpty ? observations : shipment.observations,
        completedAt: completedAtStr,
      );

      // Release lock so others can conduct subsequent admissions
      if (_activeShipmentId == shipmentId) {
        _activeClaimantNickname = null;
        _activeClaimantEmail = null;
        _activeClaimantName = null;
        _activeShipmentId = null;
      }
    });

    return true;
  }

  void _openAdmissionProcess(AdmissionShipment shipment) {
    final currentNickname = UserSession.currentUsername;
    final currentEmail = UserSession.currentEmail;
    final currentName = UserSession.currentName;

    // Check if another employee already locked the admission channel
    if (_isLockedByOther(currentNickname)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Admisión bloqueada: Solo un empleado puede procesar admisiones a la vez. Actualmente en proceso por $_activeClaimantNickname.',
          ),
          backgroundColor: dangerCoral,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    // Automatically assign active admission lock to current user upon starting
    _claimAdmission(
      shipmentId: shipment.id,
      userNickname: currentNickname,
      userEmail: currentEmail,
      userName: currentName,
    );

    final nicknameConfirmController =
        TextEditingController(text: currentNickname);
    final emailConfirmController =
        TextEditingController(text: currentEmail);
    final passwordConfirmController =
        TextEditingController(text: UserSession.currentPassword);
    final obsController =
        TextEditingController(text: shipment.observations ?? '');
    bool obscurePassword = true;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              backgroundColor: darkSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: darkBorderColor),
              ),
              title: Row(
                children: [
                  const Icon(Icons.move_to_inbox_rounded, color: activeGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Admisión de Productos (${shipment.id})',
                      style: const TextStyle(
                        color: primaryTextColor,
                        fontSize: 17,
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
                    // Delivery Details
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: darkCardColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: darkBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Proveedor: ${shipment.supplier}',
                            style: const TextStyle(
                              color: primaryTextColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Fecha programada: ${shipment.expectedDate}',
                            style: const TextStyle(
                              color: secondaryTextColor,
                              fontSize: 11,
                            ),
                          ),
                          const Divider(color: darkBorderColor, height: 16),
                          const Text(
                            'Productos y cantidades esperadas:',
                            style: TextStyle(
                              color: activeGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...shipment.items.map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_box_outlined,
                                      size: 14, color: activeGreen),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${item.name} (${item.quantity} ${item.unit})',
                                      style: const TextStyle(
                                        color: primaryTextColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    item.category,
                                    style: const TextStyle(
                                      color: secondaryTextColor,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Automatic assigned employee (Read only display)
                    const Text(
                      'Empleado receptor asignado (Sesión actual):',
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: TextEditingController(
                        text: '$currentNickname ($currentName - $currentEmail)',
                      ),
                      enabled: false,
                      style: const TextStyle(
                        color: activeGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.black38,
                        prefixIcon: const Icon(Icons.lock_rounded,
                            size: 18, color: activeGreen),
                        helperText:
                            'Fijado automáticamente al usuario en sesión. No se pueden poner otros empleados.',
                        helperMaxLines: 2,
                        helperStyle: const TextStyle(
                            color: secondaryTextColor, fontSize: 10),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: activeGreen.withValues(alpha: 0.5)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Security Confirmation per spec F-04: Nickname, Email, Password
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
                                'Confirmación de Seguridad',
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
                            'Verifique su nickname y confirme con su correo electrónico y contraseña para recibir:',
                            style: TextStyle(
                              color: secondaryTextColor,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Nickname confirmation
                          TextField(
                            controller: nicknameConfirmController,
                            style: const TextStyle(
                                color: primaryTextColor, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Nickname del receptor',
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

                          // Email confirmation
                          TextField(
                            controller: emailConfirmController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(
                                color: primaryTextColor, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Correo electrónico',
                              hintText: 'Ingresa tu correo ($currentEmail)',
                              hintStyle: const TextStyle(
                                  color: Color(0xFF64748B), fontSize: 11),
                              labelStyle: const TextStyle(
                                  color: secondaryTextColor, fontSize: 12),
                              prefixIcon: const Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 18,
                                  color: secondaryTextColor),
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

                          // Password confirmation
                          TextField(
                            controller: passwordConfirmController,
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
                    const SizedBox(height: 14),

                    // Observations
                    TextField(
                      controller: obsController,
                      maxLines: 2,
                      style: const TextStyle(
                          color: primaryTextColor, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Observaciones de entrega (opcional)',
                        labelStyle: const TextStyle(
                            color: secondaryTextColor, fontSize: 12),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: darkBorderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: activeGreen),
                        ),
                      ),
                    ),

                    if (dialogError != null) ...[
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
                                dialogError!,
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
                  onPressed: () {
                    // Spec F-04: Cancelar / Liberar Turno frees the admission channel and resets state
                    _releaseClaim(shipment.id);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Cancelar / Liberar Turno',
                      style: TextStyle(color: secondaryTextColor)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final enteredNickname =
                        nicknameConfirmController.text.trim().toLowerCase();
                    final enteredEmail =
                        emailConfirmController.text.trim().toLowerCase();
                    final enteredPassword =
                        passwordConfirmController.text.trim();

                    final expectedNickname = currentNickname.toLowerCase();
                    final expectedEmail = currentEmail.toLowerCase();
                    final expectedPassword = UserSession.currentPassword;

                    if (enteredNickname.isEmpty ||
                        enteredEmail.isEmpty ||
                        enteredPassword.isEmpty) {
                      setDialogState(() {
                        dialogError =
                            'Debe ingresar su nickname, correo y contraseña para confirmar la recepción.';
                      });
                      return;
                    }

                    if (enteredNickname != expectedNickname) {
                      setDialogState(() {
                        dialogError =
                            'El nickname no coincide con el receptor autorizado ($currentNickname).';
                      });
                      return;
                    }

                    if (enteredEmail != expectedEmail) {
                      setDialogState(() {
                        dialogError =
                            'El correo no coincide con el usuario en sesión ($currentEmail).';
                      });
                      return;
                    }

                    if (enteredPassword != expectedPassword) {
                      setDialogState(() {
                        dialogError =
                            'Contraseña incorrecta. Verifique sus credenciales.';
                      });
                      return;
                    }

                    // Complete the admission and deposit to inventory
                    _completeAdmission(
                      shipmentId: shipment.id,
                      userNickname: currentNickname,
                      userEmail: currentEmail,
                      userName: currentName,
                      observations: obsController.text.trim(),
                    );

                    Navigator.pop(ctx);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Admisión de "${shipment.supplier}" completada con éxito por $currentNickname. Existencias actualizadas en el inventario.',
                        ),
                        backgroundColor: emeraldBrand,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: emeraldBrand,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Completar Admisión'),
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
    final currentNickname = UserSession.currentUsername;
    final currentEmail = UserSession.currentEmail;

    return AdmissionPage(
      shipments: _shipments,
      currentEmail: currentEmail,
      isLockedByOther: _isLockedByOther(currentNickname),
      activeClaimantName: _activeClaimantName ?? _activeClaimantNickname,
      activeClaimantEmail: _activeClaimantEmail,
      onOpenAdmission: _openAdmissionProcess,
    );
  }
}
