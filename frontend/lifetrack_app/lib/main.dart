import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

const String baseUrl = 'http://127.0.0.1:8000';
int usuarioId = 1;

void main() {
  runApp(const LifeTrackApp());
}

class LifeTrackApp extends StatelessWidget {
  const LifeTrackApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const LoginPage(),
    );
  }
}

// ── LOGIN ──────────────────────────────────────────────────
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final nombreCtrl = TextEditingController();
  final contrasenaCtrl = TextEditingController();
  bool cargando = false;
  String? error;

  Future<void> iniciarSesion() async {
    if (nombreCtrl.text.isEmpty || contrasenaCtrl.text.isEmpty) return;
    setState(() { cargando = true; error = null; });
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nombre': nombreCtrl.text, 'contrasena': contrasenaCtrl.text}),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        usuarioId = data['id'];
        if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
      } else {
        setState(() { error = 'Nombre o contraseña incorrectos'; cargando = false; });
      }
    } catch (e) {
      setState(() { error = 'Error de conexión con el servidor'; cargando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6C63FF), Color(0xFF3B37C8), Color(0xFF43C59E)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // Logo animado
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.track_changes, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text('LifeTrack', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                  const Text('Tu copiloto de vida personal', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 48),
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Bienvenido de vuelta 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Ingresa tus datos para continuar', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 24),
                        if (error != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                            child: Row(children: [
                              Icon(Icons.error_outline, color: Colors.red[400], size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(error!, style: TextStyle(color: Colors.red[700], fontSize: 13))),
                            ]),
                          ),
                        TextField(
                          controller: nombreCtrl,
                          decoration: InputDecoration(
                            labelText: 'Nombre de usuario',
                            prefixIcon: const Icon(Icons.person_outline),
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: contrasenaCtrl,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock_outline),
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: cargando ? null : iniciarSesion,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C63FF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: cargando
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Entrar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegistroPage())),
                            child: RichText(
                              text: const TextSpan(
                                text: '¿No tienes cuenta? ',
                                style: TextStyle(color: Colors.grey),
                                children: [TextSpan(text: 'Regístrate aquí', style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold))],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── REGISTRO ───────────────────────────────────────────────
class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});
  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final nombreCtrl = TextEditingController();
  final contrasenaCtrl = TextEditingController();
  final presupuestoCtrl = TextEditingController();
  bool cargando = false;
  String? error;
  String frecuenciaIngreso = 'mensual';

  Future<void> registrar() async {
    if (nombreCtrl.text.isEmpty || contrasenaCtrl.text.isEmpty || presupuestoCtrl.text.isEmpty) return;
    setState(() { cargando = true; error = null; });
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/usuarios/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombre': nombreCtrl.text,
          'contrasena': contrasenaCtrl.text,
          'presupuesto_mensual': double.parse(presupuestoCtrl.text),
          'frecuencia_ingreso': frecuenciaIngreso,
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        usuarioId = data['id'];
        if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashboardPage()), (_) => false);
      } else {
        final data = jsonDecode(res.body);
        setState(() { error = data['detail'] ?? 'Error al registrar'; cargando = false; });
      }
    } catch (e) {
      setState(() { error = 'Error de conexión'; cargando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6C63FF), Color(0xFF3B37C8), Color(0xFF43C59E)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.track_changes, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  const Text('LifeTrack', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                  const SizedBox(height: 48),
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Crear cuenta ✨', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text('Llena tus datos para empezar', style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 24),
                        if (error != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                            child: Row(children: [
                              Icon(Icons.error_outline, color: Colors.red[400], size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(error!, style: TextStyle(color: Colors.red[700], fontSize: 13))),
                            ]),
                          ),
                        _buildTextField(nombreCtrl, '¿Cómo te llamas?', Icons.person_outline),
                        const SizedBox(height: 16),
                        _buildTextField(contrasenaCtrl, 'Contraseña', Icons.lock_outline, obscure: true),
                        const SizedBox(height: 16),
                        _buildTextField(presupuestoCtrl, 'Ingreso por periodo (\$)', Icons.wallet_outlined, numero: true),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: frecuenciaIngreso,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down),
                              items: const [
                                DropdownMenuItem(value: 'mensual', child: Text('💰 Ingreso mensual')),
                                DropdownMenuItem(value: 'quincenal', child: Text('💰 Ingreso quincenal')),
                                DropdownMenuItem(value: 'semanal', child: Text('💰 Ingreso semanal')),
                              ],
                              onChanged: (v) => setState(() => frecuenciaIngreso = v!),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: cargando ? null : registrar,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C63FF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: cargando
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Crear cuenta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: RichText(
                              text: const TextSpan(
                                text: '¿Ya tienes cuenta? ',
                                style: TextStyle(color: Colors.grey),
                                children: [TextSpan(text: 'Inicia sesión', style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold))],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, {bool obscure = false, bool numero = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: numero ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2)),
      ),
    );
  }
}

// ── DASHBOARD ──────────────────────────────────────────────
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    const DashboardHome(),
    const MetasPage(),
    const GastosPage(),
    const HabitosPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings), label: 'Metas'),
          NavigationDestination(icon: Icon(Icons.wallet_outlined), selectedIcon: Icon(Icons.wallet), label: 'Gastos'),
          NavigationDestination(icon: Icon(Icons.local_fire_department_outlined), selectedIcon: Icon(Icons.local_fire_department), label: 'Hábitos'),
        ],
      ),
    );
  }
}

// ── DASHBOARD HOME ─────────────────────────────────────────
class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});
  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  Map<String, dynamic>? dashboard;
  bool cargando = true;

  final List<String> frases = [
    "El éxito es la suma de pequeños esfuerzos repetidos día tras día. 💪",
    "No tienes que ser grande para empezar, pero tienes que empezar para ser grande. 🚀",
    "Cada peso ahorrado hoy es una libertad ganada mañana. 💰",
    "Los hábitos son los ladrillos con los que construyes tu mejor versión. 🏗️",
    "Un día a la vez, un hábito a la vez, una meta a la vez. ✨",
    "El mejor momento para empezar fue ayer. El segundo mejor es ahora. ⏰",
    "Tu futuro yo te agradecerá las decisiones que tomes hoy. 🌟",
    "Pequeños pasos todos los días llevan a grandes cambios. 👣",
    "No se trata de ser perfecto, se trata de ser consistente. 🎯",
    "Cada hábito que formas es una inversión en ti mismo. 🌱",
  ];

  String get fraseDelDia => frases[DateTime.now().day % frases.length];

  double _calcularPuntaje() {
    int puntos = 0;
    if ((dashboard?['metas_activas'] ?? 0) > 0) puntos++;
    if (!(dashboard?['alerta'] ?? false)) puntos++;
    if ((dashboard?['habitos'] as List?)?.isNotEmpty ?? false) puntos++;
    return puntos / 3;
  }

  Color _colorPuntaje() {
    final p = _calcularPuntaje();
    if (p >= 0.8) return const Color(0xFF43C59E);
    if (p >= 0.5) return Colors.orange;
    return Colors.red;
  }

  String _mensajeSemana() {
    final p = _calcularPuntaje();
    if (p >= 0.8) return '¡Vas increíble esta semana! 🌟';
    if (p >= 0.5) return 'Vas bien, pero puedes mejorar 💪';
    return 'Esta semana puedes hacerlo mejor 🚀';
  }

  @override
  void initState() {
    super.initState();
    cargarDashboard();
  }

  Future<void> cargarDashboard() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/dashboard/$usuarioId'));
      if (res.statusCode == 200) {
        setState(() { dashboard = jsonDecode(res.body); cargando = false; });
      }
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  void cerrarSesion() {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: cargarDashboard,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 160,
                    floating: false,
                    pinned: true,
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    actions: [
                      IconButton(icon: const Icon(Icons.logout), onPressed: cerrarSesion),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF43C59E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '¡Hola, ${dashboard?['nombre'] ?? 'usuario'}! 👋',
                                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                const Text('Aquí está tu resumen de hoy', style: TextStyle(color: Colors.white70, fontSize: 14)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Frase del día
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF43C59E)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                                child: const Text('💬', style: TextStyle(fontSize: 24)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(fraseDelDia, style: const TextStyle(color: Colors.white, fontSize: 13, fontStyle: FontStyle.italic)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Resumen semanal
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Text('📊', style: TextStyle(fontSize: 20)),
                                  SizedBox(width: 8),
                                  Text('Tu resumen', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _StatSemana(emoji: '🎯', valor: '${dashboard?['metas_activas'] ?? 0}', label: 'Metas'),
                                  _StatSemana(emoji: '💸', valor: '\$${dashboard?['total_gastos_grandes'] ?? 0}', label: 'Gastos grandes'),
                                  _StatSemana(emoji: '🔥', valor: '${(dashboard?['habitos'] as List?)?.length ?? 0}', label: 'Hábitos'),
                                ],
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: _calcularPuntaje(),
                                  minHeight: 8,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation(_colorPuntaje()),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(_mensajeSemana(), style: TextStyle(fontSize: 12, color: _colorPuntaje(), fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _ResumenCard(
                          titulo: 'Presupuesto mensual',
                          valor: '\$${dashboard?['presupuesto_mensual'] ?? 0}',
                          subtitulo: 'Gastos grandes: \$${dashboard?['total_gastos_grandes'] ?? 0}',
                          color: const Color(0xFF6C63FF),
                          icono: Icons.account_balance_wallet,
                          alerta: dashboard?['alerta'] ?? false,
                        ),
                        const SizedBox(height: 12),
                        _ResumenCard(
                          titulo: 'Metas activas',
                          valor: '${dashboard?['metas_activas'] ?? 0} metas',
                          subtitulo: 'Toca Metas para ver el detalle',
                          color: const Color(0xFF43C59E),
                          icono: Icons.savings,
                          alerta: false,
                        ),
                        const SizedBox(height: 12),
                        _ResumenCard(
                          titulo: 'Hábitos',
                          valor: '${(dashboard?['habitos'] as List?)?.length ?? 0} activos',
                          subtitulo: 'Toca Hábitos para ver rachas',
                          color: const Color(0xFFFF6B6B),
                          icono: Icons.local_fire_department,
                          alerta: false,
                        ),
                        const SizedBox(height: 80),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatSemana extends StatelessWidget {
  final String emoji, valor, label;
  const _StatSemana({required this.emoji, required this.valor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

class _ResumenCard extends StatelessWidget {
  final String titulo, valor, subtitulo;
  final Color color;
  final IconData icono;
  final bool alerta;

  const _ResumenCard({required this.titulo, required this.valor, required this.subtitulo, required this.color, required this.icono, required this.alerta});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icono, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                Text(valor, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(subtitulo, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
          if (alerta)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
            ),
        ],
      ),
    );
  }
}

// ── METAS ──────────────────────────────────────────────────
class MetasPage extends StatefulWidget {
  const MetasPage({super.key});
  @override
  State<MetasPage> createState() => _MetasPageState();
}

class _MetasPageState extends State<MetasPage> {
  List metas = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarMetas();
  }

  Future<void> cargarMetas() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/metas/$usuarioId'));
      if (res.statusCode == 200) {
        setState(() { metas = jsonDecode(res.body); cargando = false; });
      }
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  Future<void> _abonarMeta(int metaId) async {
    final montoCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Abonar a meta 💰'),
        content: TextField(
          controller: montoCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: '¿Cuánto quieres abonar? (\$)',
            prefixIcon: const Icon(Icons.savings),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (montoCtrl.text.isEmpty) return;
              final res = await http.patch(Uri.parse('$baseUrl/metas/$metaId/abonar?monto=${montoCtrl.text}'));
              final data = jsonDecode(res.body);
              Navigator.pop(ctx);
              cargarMetas();
              if (data['estado'] == 'completada' && mounted) {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    title: const Text('🎉 ¡Meta completada!'),
                    content: const Text('¡Felicidades! Lograste tu meta de ahorro. ¡Sigue así!'),
                    actions: [
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43C59E), foregroundColor: Colors.white),
                        child: const Text('¡Gracias!'),
                      ),
                    ],
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43C59E), foregroundColor: Colors.white),
            child: const Text('Abonar'),
          ),
        ],
      ),
    );
  }

  Future<void> _mostrarFormulario() async {
    final nombreCtrl = TextEditingController();
    final montoCtrl = TextEditingController();
    DateTime? fechaSeleccionada;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Nueva meta de ahorro 🎯'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: '¿Para qué quieres ahorrar?')),
              const SizedBox(height: 8),
              TextField(controller: montoCtrl, decoration: const InputDecoration(labelText: 'Monto total (\$)'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(fechaSeleccionada == null
                    ? 'Selecciona fecha límite'
                    : 'Fecha: ${fechaSeleccionada!.day}/${fechaSeleccionada!.month}/${fechaSeleccionada!.year}'),
                trailing: const Icon(Icons.calendar_today, color: Color(0xFF6C63FF)),
                onTap: () async {
                  final f = await showDatePicker(context: ctx, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2030));
                  if (f != null) setS(() => fechaSeleccionada = f);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (nombreCtrl.text.isEmpty || montoCtrl.text.isEmpty || fechaSeleccionada == null) return;
                await http.post(
                  Uri.parse('$baseUrl/metas/'),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({
                    'usuario_id': usuarioId,
                    'nombre': nombreCtrl.text,
                    'monto_total': double.parse(montoCtrl.text),
                    'fecha_limite': '${fechaSeleccionada!.year}-${fechaSeleccionada!.month.toString().padLeft(2, '0')}-${fechaSeleccionada!.day.toString().padLeft(2, '0')}',
                  }),
                );
                Navigator.pop(ctx);
                cargarMetas();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF), foregroundColor: Colors.white),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mis Metas 🎯', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarFormulario,
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva meta'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : metas.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🎯', style: TextStyle(fontSize: 60)),
                      const SizedBox(height: 16),
                      const Text('No tienes metas aún', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Toca + para crear tu primera meta', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: metas.length,
                  itemBuilder: (ctx, i) {
                    final m = metas[i];
                    final completada = m['estado'] == 'completada';
                    final progreso = (m['monto_actual'] / m['monto_total']).clamp(0.0, 1.0);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15)],
                        border: completada ? Border.all(color: const Color(0xFF43C59E), width: 2) : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(m['nombre'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                                completada
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(color: const Color(0xFF43C59E), borderRadius: BorderRadius.circular(20)),
                                        child: const Text('✅ Completada', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      )
                                    : Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(20)),
                                        child: Text('📅 ${m['fecha_limite']}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                      ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('\$${m['monto_actual']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF43C59E))),
                                Text('de \$${m['monto_total']}', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progreso,
                                minHeight: 12,
                                backgroundColor: Colors.grey[100],
                                valueColor: AlwaysStoppedAnimation(completada ? const Color(0xFF43C59E) : const Color(0xFF6C63FF)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('${(progreso * 100).toStringAsFixed(0)}% completado', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                            if (!completada) ...[
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _abonarMeta(m['id']),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF43C59E),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Abonar', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// ── GASTOS ─────────────────────────────────────────────────
class GastosPage extends StatefulWidget {
  const GastosPage({super.key});
  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  Map<String, dynamic>? datos;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarGastos();
  }

  Future<void> cargarGastos() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/gastos/$usuarioId'));
      if (res.statusCode == 200) {
        setState(() { datos = jsonDecode(res.body); cargando = false; });
      }
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  Future<void> _mostrarFormulario() async {
    final descCtrl = TextEditingController();
    final montoCtrl = TextEditingController();
    String categoria = 'general';
    bool esGrande = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Nuevo gasto 💸'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
              const SizedBox(height: 8),
              TextField(controller: montoCtrl, decoration: const InputDecoration(labelText: 'Monto (\$)'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: categoria,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: ['general', 'comida', 'entretenimiento', 'transporte', 'salud', 'ropa']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setS(() => categoria = v!),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('¿Es un gasto grande?'),
                subtitle: const Text('Concierto, viaje, etc.'),
                value: esGrande,
                activeColor: const Color(0xFF6C63FF),
                onChanged: (v) => setS(() => esGrande = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (descCtrl.text.isEmpty || montoCtrl.text.isEmpty) return;
                final res = await http.post(
                  Uri.parse('$baseUrl/gastos/'),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({
                    'usuario_id': usuarioId,
                    'descripcion': descCtrl.text,
                    'monto': double.parse(montoCtrl.text),
                    'categoria': categoria,
                    'es_grande': esGrande,
                  }),
                );
                final respuesta = jsonDecode(res.body);
                Navigator.pop(ctx);
                if (respuesta['alerta_presupuesto'] == true && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('⚠️ Tus gastos grandes superan tu presupuesto'),
                      backgroundColor: Colors.orange[700],
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
                cargarGastos();
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF), foregroundColor: Colors.white),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gastos = datos?['gastos'] as List? ?? [];
    final alerta = datos?['alerta'] ?? false;
    final total = datos?['total_grandes'] ?? 0;
    final presupuesto = datos?['presupuesto_mensual'] ?? 0;
    final porcentaje = presupuesto > 0 ? (total / presupuesto).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Gastos 💸', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarFormulario,
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo gasto'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Resumen de presupuesto
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: alerta ? Colors.orange[50] : Colors.green[50],
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: alerta ? Colors.orange.shade300 : Colors.green.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(alerta ? Icons.warning_amber : Icons.check_circle, color: alerta ? Colors.orange : Colors.green),
                          const SizedBox(width: 8),
                          Text(
                            alerta ? '⚠️ Presupuesto excedido' : '✅ Dentro del presupuesto',
                            style: TextStyle(fontWeight: FontWeight.bold, color: alerta ? Colors.orange[800] : Colors.green[800]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Gastos grandes: \$$total', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          Text('Límite: \$$presupuesto', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: porcentaje,
                          minHeight: 10,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation(alerta ? Colors.orange : Colors.green),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${(porcentaje * 100).toStringAsFixed(0)}% del presupuesto usado', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (gastos.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        const Text('💸', style: TextStyle(fontSize: 60)),
                        const SizedBox(height: 16),
                        const Text('No hay gastos este mes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Toca + para agregar uno', style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  )
                else
                  ...gastos.map((g) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
                      border: g['es_grande'] ? Border.all(color: Colors.orange.shade200, width: 1.5) : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: g['es_grande'] ? Colors.orange[50] : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(g['es_grande'] ? Icons.star : Icons.receipt_outlined, color: g['es_grande'] ? Colors.orange : Colors.grey[500]),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g['descripcion'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                                    child: Text(g['categoria'], style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                                  ),
                                  if (g['es_grande']) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(10)),
                                      child: const Text('Gasto grande', style: TextStyle(fontSize: 11, color: Colors.orange)),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text('-\$${g['monto']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE74C3C), fontSize: 16)),
                      ],
                    ),
                  )),
                const SizedBox(height: 80),
              ],
            ),
    );
  }
}

// ── HÁBITOS ────────────────────────────────────────────────
class HabitosPage extends StatefulWidget {
  const HabitosPage({super.key});
  @override
  State<HabitosPage> createState() => _HabitosPageState();
}

class _HabitosPageState extends State<HabitosPage> {
  List habitos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarHabitos();
  }

  Future<void> cargarHabitos() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/habitos/$usuarioId'));
      if (res.statusCode == 200) {
        setState(() { habitos = jsonDecode(res.body); cargando = false; });
      }
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  Future<void> completarHabito(int id) async {
    await http.post(Uri.parse('$baseUrl/habitos/$id/completar'));
    cargarHabitos();
  }

  Future<void> _mostrarFormulario() async {
    final nombreCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Nuevo hábito 🔥'),
        content: TextField(
          controller: nombreCtrl,
          decoration: const InputDecoration(labelText: '¿Qué hábito quieres formar?'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (nombreCtrl.text.isEmpty) return;
              await http.post(
                Uri.parse('$baseUrl/habitos/'),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({'usuario_id': usuarioId, 'nombre': nombreCtrl.text}),
              );
              Navigator.pop(ctx);
              cargarHabitos();
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C63FF), foregroundColor: Colors.white),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Hábitos 🔥', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarFormulario,
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo hábito'),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : habitos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 60)),
                      const SizedBox(height: 16),
                      const Text('No tienes hábitos aún', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Toca + para crear tu primer hábito', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: habitos.length,
                  itemBuilder: (ctx, i) {
                    final h = habitos[i];
                    final completadoHoy = h['completado_hoy'] ?? false;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        border: completadoHoy ? Border.all(color: const Color(0xFF43C59E), width: 1.5) : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: completadoHoy ? const Color(0xFF43C59E).withOpacity(0.1) : const Color(0xFFFF6B6B).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.local_fire_department,
                                color: completadoHoy ? const Color(0xFF43C59E) : const Color(0xFFFF6B6B),
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(h['nombre'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[50],
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.local_fire_department, color: Colors.orange, size: 12),
                                            const SizedBox(width: 3),
                                            Text('${h['racha_actual']} días', style: const TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      if (h['racha_maxima'] > 0) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(10)),
                                          child: Row(
                                            children: [
                                              const Text('🏆', style: TextStyle(fontSize: 11)),
                                              const SizedBox(width: 3),
                                              Text('Máx: ${h['racha_maxima']}', style: const TextStyle(fontSize: 11, color: Colors.amber, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => completarHabito(h['id']),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: completadoHoy ? const Color(0xFF43C59E) : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                  border: completadoHoy ? null : Border.all(color: Colors.grey.shade300),
                                ),
                                child: Icon(
                                  completadoHoy ? Icons.check : Icons.circle_outlined,
                                  color: completadoHoy ? Colors.white : Colors.grey[400],
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}