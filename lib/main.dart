import 'screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/medicamento.dart';
import 'services/medicamento_service.dart';
import 'screens/add_medicamento_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MediAlertApp());
}

class MediAlertApp extends StatelessWidget {
  const MediAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediAlert Senior',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF93430B)),
        scaffoldBackgroundColor: const Color(0xFFFFD6CC),
      ),
      home: const LoginScreen(),
    );
  }
}

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  String? rangoSeleccionado;

  final List<String> rangos = [
    '18 - 40 años',
    '41 - 60 años',
    '61 - 75 años',
    '76 años o más',
  ];

  void continuar() {
    if (rangoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un rango de edad')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(rangoEdad: rangoSeleccionado!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFD6CC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_outline,
                    size: 55,
                    color: Color(0xFFD43D3D),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Configuración del\npaciente',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Selecciona tu rango de edad',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ...rangos.map((rango) {
                        final seleccionado = rangoSeleccionado == rango;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  rangoSeleccionado = rango;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: seleccionado
                                    ? const Color(0xFF8B3F05)
                                    : const Color(0xFFA94F2A),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                rango,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: continuar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B3F05),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Continuar',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String rangoEdad;

  const HomeScreen({super.key, required this.rangoEdad});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Medicamento> medicamentos = [];

  @override
  void initState() {
    super.initState();
    cargarMedicamentos();
  }

  void cargarMedicamentos() {
    setState(() {
      medicamentos = MedicamentoService.obtenerMedicamentos();
    });
  }

  Future<void> abrirAgregarMedicamento() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddMedicamentoScreen()),
    );

    cargarMedicamentos();
  }

  void eliminarMedicamento(int index) {
    MedicamentoService.eliminarMedicamento(index);
    cargarMedicamentos();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Medicamento eliminado')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFD6CC),
      appBar: AppBar(
        title: const Text('Mis Medicamentos'),
        backgroundColor: const Color(0xFF8B3F05),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Paciente: ${widget.rangoEdad}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.calendar_month,
                    size: 55,
                    color: Color(0xFFD43D3D),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Hoy',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: medicamentos.isEmpty
                  ? const Center(
                      child: Text(
                        'No tienes medicamentos programados para hoy',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: medicamentos.length,
                      itemBuilder: (context, index) {
                        final medicamento = medicamentos[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(
                              Icons.medication,
                              color: Color(0xFFD43D3D),
                            ),
                            title: Text(
                              medicamento.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${medicamento.dias.join(", ")} - ${medicamento.hora}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                eliminarMedicamento(index);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(
              height: 58,
              child: ElevatedButton.icon(
                onPressed: abrirAgregarMedicamento,
                icon: const Icon(Icons.add),
                label: const Text('Añadir medicamento'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B3F05),
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
