import 'package:flutter/material.dart';
import 'package:nevara_emp/models/user_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Screen for employee authentication / lobby in Nevara Fresh.
/// Uses an asynchronous Future flow to validate credentials against Supabase.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController =
      TextEditingController(text: 'carlos.mendoza');
  final TextEditingController _passwordController =
      TextEditingController(text: 'password123');
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  static const Color darkBackground = Color(0xFF16181E);
  static const Color darkCardColor = Color(0xFF21252E);
  static const Color darkBorderColor = Color(0xFF323744);
  static const Color primaryTextColor = Color(0xFFF1F5F9);
  static const Color secondaryTextColor = Color(0xFF94A3B8);
  static const Color activeGreen = Color(0xFF81C784);
  static const Color emeraldBrand = Color(0xFF0F8478);
  static const Color dangerCoral = Color(0xFFFF8A80);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Handles employee authentication asynchronously (Future: pedir y esperar).
  ///
  /// 1. "Pedir": Emite la solicitud a Supabase consultando la tabla 'empleados'
  ///    filtrando por nickname y contrasena.
  /// 2. "Esperar" (await): Pausa la ejecución de esta función mientras viajan
  ///    los datos por la red, permitiendo que la interfaz muestre el spinner de carga.
  Future<void> _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor ingresa tu nickname y contraseña.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Pedir a Supabase y esperar la respuesta
      final response = await Supabase.instance.client
          .from('empleados')
          .select()
          .eq('nickname', username)
          .eq('contrasena', password)
          .maybeSingle();

      if (response != null) {
        // Credenciales correctas encontradas en Supabase
        UserSession.setSessionFromSupabase(
          username: response['nickname'] ?? username,
          password: password,
          name: response['nombre'] ?? username,
          email: response['correo'] ?? '$username@nevarafresh.com',
          role: response['rol'],
          storeId: response['tienda_id'],
          storeName: response['tienda_nombre'],
        );

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        // No se encontró ningún empleado con ese nickname y contraseña
        setState(() {
          _errorMessage =
              'Credenciales incorrectas. Verifica tu nickname y contraseña.';
        });
      }
    } on PostgrestException catch (e) {
      // Manejo específico si la tabla 'empleados' aún no existe en Supabase
      if (e.code == '42P01') {
        setState(() {
          _errorMessage =
              'La tabla "empleados" aún no ha sido creada en Supabase. Debes ejecutar el script SQL en el dashboard.';
        });
      } else {
        setState(() {
          _errorMessage = 'Error en Supabase (${e.code}): ${e.message}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión con el servidor: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Permite iniciar sesión con datos locales de prueba si aún no se ha creado la tabla en Supabase.
  void _loginOfflineFallback() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    UserSession.login(
      username: username.isNotEmpty ? username : 'carlos.mendoza',
      password: password.isNotEmpty ? password : 'password123',
    );

    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header: Supermarket logo & App name in top-left
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: emeraldBrand.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shopping_basket_rounded,
                      color: activeGreen,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Nevara Fresh',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryTextColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),

              // Welcome greetings
              const Text(
                '¡Bienvenido!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ingresa tus credenciales de empleado para acceder al portal.',
                style: TextStyle(
                  fontSize: 15,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 36),

              // Nickname field
              const Text(
                'Nickname del empleado',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _usernameController,
                keyboardType: TextInputType.text,
                enabled: !_isLoading,
                style: const TextStyle(color: primaryTextColor),
                decoration: InputDecoration(
                  hintText: 'ej. carlos.mendoza',
                  hintStyle: const TextStyle(color: secondaryTextColor),
                  prefixIcon: const Icon(Icons.person_outline_rounded,
                      color: secondaryTextColor),
                  filled: true,
                  fillColor: darkCardColor,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: darkBorderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: darkBorderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: activeGreen, width: 1.8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Password field
              const Text(
                'Contraseña',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: secondaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                enabled: !_isLoading,
                style: const TextStyle(color: primaryTextColor),
                decoration: InputDecoration(
                  hintText: '••••••••',
                  hintStyle: const TextStyle(color: secondaryTextColor),
                  prefixIcon: const Icon(Icons.lock_outline_rounded,
                      color: secondaryTextColor),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: secondaryTextColor,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: darkCardColor,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: darkBorderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: darkBorderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: activeGreen, width: 1.8),
                  ),
                ),
              ),

              // Error feedback box
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: dangerCoral.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: dangerCoral.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              color: dangerCoral, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: dangerCoral,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_errorMessage!.contains('tabla "empleados"')) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _loginOfflineFallback,
                          style: TextButton.styleFrom(
                            foregroundColor: activeGreen,
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                          ),
                          child: const Text(
                            'Ingresar en modo local (demostración) →',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Login Button with Loading indicator
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: emeraldBrand,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 20),

              // Hint about credentials
              Center(
                child: Text(
                  'Usuario de prueba: carlos.mendoza | Contraseña: password123',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
