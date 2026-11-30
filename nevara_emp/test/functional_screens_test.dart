import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevara_emp/models/inventory_repository.dart';
import 'package:nevara_emp/models/user_session.dart';
import 'package:nevara_emp/screens/admission_screen.dart';
import 'package:nevara_emp/screens/incidents_screen.dart';
import 'package:nevara_emp/screens/inventory_screen.dart';
import 'package:nevara_emp/screens/tasks_screen.dart';

void main() {
  setUp(() {
    UserSession.login(
      username: 'carlos.mendoza',
      password: 'password123',
    );
  });

  group('TasksScreen Functionality (F-03)', () {
    testWidgets('renders tasks with Faltante, En proceso, and Terminadas states',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TasksScreen()),
      );
      await tester.pumpAndSettle();

      // Check filters
      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Faltantes'), findsOneWidget);
      expect(find.text('En proceso'), findsWidgets);
      expect(find.text('Terminadas'), findsOneWidget);

      // Check status indicators are present
      expect(find.text('Faltante'), findsWidgets);
      expect(find.text('Completada'), findsWidgets);
    });

    testWidgets('F-03: No permite crear tareas desde la pantalla del empleado',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TasksScreen()),
      );
      await tester.pumpAndSettle();

      // According to spec F-03, creating new tasks must be out of reach for the employee
      expect(find.text('Nueva Tarea'), findsNothing);
      expect(find.byIcon(Icons.add), findsNothing);
    });

    testWidgets('filtering tasks updates list by state',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TasksScreen()),
      );
      await tester.pumpAndSettle();

      // Tap on 'Faltantes'
      await tester.tap(find.text('Faltantes'));
      await tester.pumpAndSettle();
      expect(find.text('Faltante'), findsWidgets);
      expect(find.text('Completada'), findsNothing);

      // Tap on 'Terminadas'
      await tester.tap(find.text('Terminadas'));
      await tester.pumpAndSettle();
      expect(find.text('Completada'), findsWidgets);
      expect(find.text('Faltante'), findsNothing);
    });
  });

  group('InventoryScreen Functionality (F-01)', () {
    testWidgets('F-01: No presenta opción para agregar producto nuevo en inventario',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: InventoryScreen()),
      );
      await tester.pumpAndSettle();

      // Adding new products was removed per requirements (only modify stock)
      expect(find.text('Agregar Producto'), findsNothing);
    });

    testWidgets('allows quick decrement and increment operations',
        (WidgetTester tester) async {
      final repo = InventoryRepository.instance;
      final initialStock = repo.items.first.totalAvailable;

      await tester.pumpWidget(
        const MaterialApp(home: InventoryScreen()),
      );
      await tester.pumpAndSettle();

      // Tap "Vender -1" on the first product
      final sellButtons = find.text('Vender -1');
      expect(sellButtons, findsWidgets);

      await tester.tap(sellButtons.first);
      await tester.pump();

      expect(repo.items.first.totalAvailable, equals(initialStock - 1));

      // Tap "Agregar +1" on the first product
      final addButtons = find.text('Agregar +1');
      expect(addButtons, findsWidgets);

      await tester.tap(addButtons.first);
      await tester.pump();

      expect(repo.items.first.totalAvailable, equals(initialStock));
    });

    testWidgets(
        'F-01: Modificar inventario agrega unidades validando identidad del empleado con nickname y contraseña',
        (WidgetTester tester) async {
      final repo = InventoryRepository.instance;
      final initialStock = repo.items.first.totalAvailable;

      await tester.pumpWidget(
        const MaterialApp(home: InventoryScreen()),
      );
      await tester.pumpAndSettle();

      // Tap on "Modificar inventario" button on first item
      final adjustButtons = find.text('Modificar inventario');
      expect(adjustButtons, findsWidgets);
      await tester.tap(adjustButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Verificación de Identidad (Empleado)'), findsOneWidget);

      // Test with invalid password first
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        'wrongpass',
      );
      await tester.pump();

      await tester.tap(find.text('Confirmar Ajuste'));
      await tester.pumpAndSettle();

      expect(
        find.text(
            'Credenciales incorrectas. Verifique el nickname y la contraseña del empleado en sesión.'),
        findsOneWidget,
      );
      // Stock remains unchanged
      expect(repo.items.first.totalAvailable, equals(initialStock));

      // Now enter valid credentials and specify +10 units
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        'password123',
      );
      // Change quantity to 10
      final qtyFinder = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText?.contains('Cantidad a agregar') ==
                true,
      );
      expect(qtyFinder, findsOneWidget);
      await tester.enterText(qtyFinder, '10');
      await tester.pump();

      await tester.tap(find.text('Confirmar Ajuste'));
      await tester.pumpAndSettle();

      // Dialog closed and stock increased by 10
      expect(find.text('Verificación de Identidad (Empleado)'), findsNothing);
      expect(repo.items.first.totalAvailable, equals(initialStock + 10));
    });

    testWidgets(
        'F-01: Modificar inventario impide dejar existencia negativa al retirar',
        (WidgetTester tester) async {
      final repo = InventoryRepository.instance;
      final currentStock = repo.items.first.totalAvailable;

      await tester.pumpWidget(
        const MaterialApp(home: InventoryScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Modificar inventario').first);
      await tester.pumpAndSettle();

      // Switch to Retirar
      await tester.tap(find.text('Retirar'));
      await tester.pumpAndSettle();

      // Enter an excessive quantity
      final excessiveQty = (currentStock + 50).toString();
      final qtyFinder = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText?.contains('Cantidad a retirar') ==
                true,
      );
      await tester.enterText(qtyFinder, excessiveQty);
      await tester.pump();

      await tester.tap(find.text('Confirmar Ajuste'));
      await tester.pumpAndSettle();

      // Must be rejected
      expect(
        find.textContaining('No se permite existencia negativa'),
        findsOneWidget,
      );
      expect(repo.items.first.totalAvailable, equals(currentStock));

      // Cancel dialog
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    });
  });

  group('IncidentsScreen Functionality (F-02)', () {
    testWidgets(
        'F-02: requires nickname and password to complete report and allows optional description',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: IncidentsScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hacer Reporte'));
      await tester.pumpAndSettle();

      expect(find.text('Autorización Obligatoria'), findsOneWidget);
      expect(find.text('Nickname del empleado'), findsOneWidget);

      // Clear password to test requirement
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        '',
      );
      await tester.pump();

      await tester.tap(find.text('Completar Reporte'));
      await tester.pumpAndSettle();

      expect(
        find.text(
            'Debe ingresar el nickname y la contraseña para completar el reporte.'),
        findsOneWidget,
      );

      // Enter incorrect credentials
      await tester.enterText(
        find.widgetWithText(TextField, 'Nickname del empleado'),
        'wrong.user',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        'password123',
      );
      await tester.pump();

      await tester.tap(find.text('Completar Reporte'));
      await tester.pumpAndSettle();

      expect(
        find.text(
            'Credenciales incorrectas. Verifique nickname y contraseña del empleado en sesión.'),
        findsOneWidget,
      );

      // Now enter valid nickname and leave description empty (optional)
      await tester.enterText(
        find.widgetWithText(TextField, 'Nickname del empleado'),
        'carlos.mendoza',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        'password123',
      );
      await tester.pump();

      await tester.tap(find.text('Completar Reporte'));
      await tester.pumpAndSettle();

      // Dialog closed and report successfully added with carlos.mendoza as author
      expect(find.text('Autorización Obligatoria'), findsNothing);
      expect(find.text('Registrado por: carlos.mendoza'), findsWidgets);
    });

    testWidgets('F-02: filter reports by state', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: IncidentsScreen()),
      );
      await tester.pumpAndSettle();

      // Filter by "Pendiente"
      await tester.tap(find.text('Pendiente'));
      await tester.pumpAndSettle();
      expect(find.text('Pendiente'), findsWidgets);

      // Filter by "Resuelto"
      await tester.tap(find.text('Resuelto'));
      await tester.pumpAndSettle();
      expect(find.text('Resuelto'), findsWidgets);
    });
  });

  group('AdmissionScreen Concurrency and Session (F-04)', () {
    testWidgets(
        'F-04: binds receiver to session user, verifies credentials, and allows cancelling / releasing turn',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AdmissionScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Admisión de Mercancía'), findsOneWidget);
      expect(find.text('Canal de Admisión Habilitado'), findsOneWidget);

      // Tap to start admission on the first shipment
      final startButtons = find.text('Iniciar Admisión de Productos');
      expect(startButtons, findsWidgets);

      await tester.tap(startButtons.first);
      await tester.pumpAndSettle();

      // Verify delivery details and security confirmation fields
      expect(find.text('Confirmación de Seguridad'), findsOneWidget);
      expect(find.text('Nickname del receptor'), findsOneWidget);

      // Test Cancelar / Liberar Turno
      await tester.tap(find.text('Cancelar / Liberar Turno'));
      await tester.pumpAndSettle();

      expect(find.text('Confirmación de Seguridad'), findsNothing);
      expect(find.text('Canal de Admisión Habilitado'), findsOneWidget);
    });

    testWidgets(
        'F-04: completes admission with valid nickname, email and password, updating inventory',
        (WidgetTester tester) async {
      final repo = InventoryRepository.instance;

      await tester.pumpWidget(
        const MaterialApp(home: AdmissionScreen()),
      );
      await tester.pumpAndSettle();

      final startButtons = find.text('Iniciar Admisión de Productos');
      await tester.tap(startButtons.first);
      await tester.pumpAndSettle();

      // Test with wrong password first
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        'wrongpassword',
      );
      await tester.pump();

      await tester.tap(find.text('Completar Admisión'));
      await tester.pumpAndSettle();

      expect(find.text('Contraseña incorrecta. Verifique sus credenciales.'), findsOneWidget);

      // Now restore valid password
      await tester.enterText(
        find.widgetWithText(TextField, 'Contraseña de confirmación'),
        'password123',
      );
      await tester.pump();

      await tester.tap(find.text('Completar Admisión'));
      await tester.pumpAndSettle();

      // Dialog closed and admission finished
      expect(find.text('Confirmación de Seguridad'), findsNothing);
      expect(find.text('Canal de Admisión Habilitado'), findsOneWidget);

      // Inventory updated with received merchandise
      expect(
        repo.items.any(
          (item) => item.name == 'Aguacate Hass' && item.totalAvailable == 30,
        ),
        isTrue,
      );
      expect(
        repo.items.any(
          (item) => item.name == 'Papaya Maradol' && item.totalAvailable == 25,
        ),
        isTrue,
      );
    });
  });
}
