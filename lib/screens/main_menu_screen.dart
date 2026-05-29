import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/medicamento.dart';
import '../services/medicamento_service.dart';
import '../services/auth_service.dart';
import 'add_medicamento_screen.dart';
import 'login_screen.dart';

class MainMenuScreen extends StatefulWidget {
  final String rangoEdad;

  const MainMenuScreen({
    super.key,
    required this.rangoEdad,
  });

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int indiceActual = 0;
  DateTime fechaSeleccionada = DateTime.now();

  List<Medicamento> medicamentos = [];

  double get escalaEdad {
    if (widget.rangoEdad.contains('76')) return 1.35;
    if (widget.rangoEdad.contains('61')) return 1.22;
    if (widget.rangoEdad.contains('41')) return 1.10;
    return 1.0;
  }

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
      MaterialPageRoute(
        builder: (_) => const AddMedicamentoScreen(),
      ),
    );

    cargarMedicamentos();
  }

  void eliminarMedicamento(int index) {
    MedicamentoService.eliminarMedicamento(index);
    cargarMedicamentos();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Medicamento eliminado'),
      ),
    );
  }

  String diaSemanaLetra(DateTime fecha) {
    switch (fecha.weekday) {
      case DateTime.monday:
        return 'L';
      case DateTime.tuesday:
        return 'M';
      case DateTime.wednesday:
        return 'X';
      case DateTime.thursday:
        return 'J';
      case DateTime.friday:
        return 'V';
      case DateTime.saturday:
        return 'S';
      case DateTime.sunday:
        return 'D';
      default:
        return '';
    }
  }

  List<Medicamento> medicamentosDelDia(DateTime fecha) {
    final letra = diaSemanaLetra(fecha);

    return medicamentos.where((medicamento) {
      return medicamento.dias.contains(letra);
    }).toList();
  }

  bool hayMedicamentoEseDia(DateTime fecha) {
    return medicamentosDelDia(fecha).isNotEmpty;
  }

  String nombreMes(int mes) {
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];

    return meses[mes - 1];
  }

  @override
  Widget build(BuildContext context) {
    final paginas = [
      _buildInicio(),
      _buildCalendario(),
      _buildMedicamentos(),
      _buildPerfil(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tituloActual(),
          style: TextStyle(
            fontSize: 20 * escalaEdad,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: abrirAgregarMedicamento,
            icon: Icon(
              Icons.add_circle,
              size: 28 * escalaEdad,
            ),
          ),
        ],
      ),
      body: paginas[indiceActual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: indiceActual,
        height: 70 * escalaEdad,
        onDestinationSelected: (index) {
          setState(() {
            indiceActual = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendario',
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: 'Medicinas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  String tituloActual() {
    switch (indiceActual) {
      case 0:
        return 'Inicio';
      case 1:
        return 'Calendario';
      case 2:
        return 'Medicamentos';
      case 3:
        return 'Perfil';
      default:
        return 'MediAlert';
    }
  }

  Widget _buildInicio() {
    final medicamentosHoy = medicamentosDelDia(DateTime.now());

    return ListView(
      padding: EdgeInsets.all(18 * escalaEdad),
      children: [
        _tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Medicamentos de hoy',
                style: TextStyle(
                  fontSize: 22 * escalaEdad,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12 * escalaEdad),
              Text(
                '${DateTime.now().day} de ${nombreMes(DateTime.now().month)}',
                style: TextStyle(
                  fontSize: 16 * escalaEdad,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18 * escalaEdad),
        if (medicamentosHoy.isEmpty)
          _tarjeta(
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 60 * escalaEdad,
                  color: Colors.green,
                ),
                SizedBox(height: 12 * escalaEdad),
                Text(
                  'No tienes medicamentos programados para hoy',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17 * escalaEdad,
                  ),
                ),
              ],
            ),
          )
        else
          ...medicamentosHoy.map((medicamento) {
            return _medicamentoCard(medicamento);
          }),
        SizedBox(height: 18 * escalaEdad),
        SizedBox(
          height: 58 * escalaEdad,
          child: ElevatedButton.icon(
            onPressed: abrirAgregarMedicamento,
            icon: const Icon(Icons.add),
            label: Text(
              'Añadir medicamento',
              style: TextStyle(
                fontSize: 17 * escalaEdad,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalendario() {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            labelStyle: TextStyle(
              fontSize: 15 * escalaEdad,
              fontWeight: FontWeight.bold,
            ),
            tabs: const [
              Tab(text: 'Día'),
              Tab(text: 'Mes'),
              Tab(text: 'Año'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _vistaDia(),
                _vistaMes(),
                _vistaAnio(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vistaDia() {
    final medicamentosDia = medicamentosDelDia(fechaSeleccionada);

    return ListView(
      padding: EdgeInsets.all(18 * escalaEdad),
      children: [
        _selectorFecha(),
        SizedBox(height: 18 * escalaEdad),
        Text(
          'Tomas del día',
          style: TextStyle(
            fontSize: 22 * escalaEdad,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12 * escalaEdad),
        if (medicamentosDia.isEmpty)
          _tarjeta(
            child: Text(
              'No hay medicamentos para este día.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17 * escalaEdad,
              ),
            ),
          )
        else
          ...medicamentosDia.map((medicamento) {
            return _medicamentoCard(medicamento);
          }),
      ],
    );
  }

  Widget _selectorFecha() {
    return _tarjeta(
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                fechaSeleccionada = fechaSeleccionada.subtract(
                  const Duration(days: 1),
                );
              });
            },
            icon: Icon(
              Icons.chevron_left,
              size: 34 * escalaEdad,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  '${fechaSeleccionada.day} de ${nombreMes(fechaSeleccionada.month)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21 * escalaEdad,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${fechaSeleccionada.year}',
                  style: TextStyle(
                    fontSize: 16 * escalaEdad,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                fechaSeleccionada = fechaSeleccionada.add(
                  const Duration(days: 1),
                );
              });
            },
            icon: Icon(
              Icons.chevron_right,
              size: 34 * escalaEdad,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vistaMes() {
    final year = fechaSeleccionada.year;
    final month = fechaSeleccionada.month;
    final totalDias = DateUtils.getDaysInMonth(year, month);

    return ListView(
      padding: EdgeInsets.all(18 * escalaEdad),
      children: [
        _tarjeta(
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    fechaSeleccionada = DateTime(year, month - 1, 1);
                  });
                },
                icon: Icon(
                  Icons.chevron_left,
                  size: 32 * escalaEdad,
                ),
              ),
              Expanded(
                child: Text(
                  '${nombreMes(month)} $year',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22 * escalaEdad,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    fechaSeleccionada = DateTime(year, month + 1, 1);
                  });
                },
                icon: Icon(
                  Icons.chevron_right,
                  size: 32 * escalaEdad,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18 * escalaEdad),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalDias,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8 * escalaEdad,
            crossAxisSpacing: 8 * escalaEdad,
          ),
          itemBuilder: (context, index) {
            final dia = index + 1;
            final fecha = DateTime(year, month, dia);
            final tieneMedicamento = hayMedicamentoEseDia(fecha);
            final esSeleccionado = DateUtils.isSameDay(fecha, fechaSeleccionada);

            return GestureDetector(
              onTap: () {
                setState(() {
                  fechaSeleccionada = fecha;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: esSeleccionado
                      ? Theme.of(context).colorScheme.primary
                      : tieneMedicamento
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '$dia',
                    style: TextStyle(
                      fontSize: 15 * escalaEdad,
                      fontWeight: FontWeight.bold,
                      color: esSeleccionado
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _vistaAnio() {
    final year = fechaSeleccionada.year;

    return ListView(
      padding: EdgeInsets.all(18 * escalaEdad),
      children: [
        _tarjeta(
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    fechaSeleccionada = DateTime(year - 1, fechaSeleccionada.month, 1);
                  });
                },
                icon: Icon(
                  Icons.chevron_left,
                  size: 32 * escalaEdad,
                ),
              ),
              Expanded(
                child: Text(
                  '$year',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24 * escalaEdad,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    fechaSeleccionada = DateTime(year + 1, fechaSeleccionada.month, 1);
                  });
                },
                icon: Icon(
                  Icons.chevron_right,
                  size: 32 * escalaEdad,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18 * escalaEdad),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 12,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12 * escalaEdad,
            crossAxisSpacing: 12 * escalaEdad,
            childAspectRatio: 2.1,
          ),
          itemBuilder: (context, index) {
            final mes = index + 1;
            final tieneAlgo = _mesTieneMedicamentos(year, mes);

            return GestureDetector(
              onTap: () {
                setState(() {
                  fechaSeleccionada = DateTime(year, mes, 1);
                });
              },
              child: Container(
                padding: EdgeInsets.all(12 * escalaEdad),
                decoration: BoxDecoration(
                  color: tieneAlgo
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(
                      tieneAlgo ? Icons.medication : Icons.calendar_month,
                      size: 26 * escalaEdad,
                    ),
                    SizedBox(width: 10 * escalaEdad),
                    Expanded(
                      child: Text(
                        nombreMes(mes),
                        style: TextStyle(
                          fontSize: 16 * escalaEdad,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  bool _mesTieneMedicamentos(int year, int month) {
    final totalDias = DateUtils.getDaysInMonth(year, month);

    for (int dia = 1; dia <= totalDias; dia++) {
      if (hayMedicamentoEseDia(DateTime(year, month, dia))) {
        return true;
      }
    }

    return false;
  }

  Widget _buildMedicamentos() {
    return ListView(
      padding: EdgeInsets.all(18 * escalaEdad),
      children: [
        SizedBox(
          height: 58 * escalaEdad,
          child: ElevatedButton.icon(
            onPressed: abrirAgregarMedicamento,
            icon: const Icon(Icons.add),
            label: Text(
              'Registrar medicamento',
              style: TextStyle(
                fontSize: 17 * escalaEdad,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(height: 18 * escalaEdad),
        if (medicamentos.isEmpty)
          _tarjeta(
            child: Text(
              'Todavía no registraste medicamentos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17 * escalaEdad,
              ),
            ),
          )
        else
          ...medicamentos.asMap().entries.map((entry) {
            final index = entry.key;
            final medicamento = entry.value;

            return _medicamentoCard(
              medicamento,
              onDelete: () => eliminarMedicamento(index),
            );
          }),
      ],
    );
  }

  Widget _buildPerfil() {
    final User? user = FirebaseAuth.instance.currentUser;

    return ListView(
      padding: EdgeInsets.all(18 * escalaEdad),
      children: [
        _tarjeta(
          child: Column(
            children: [
              CircleAvatar(
                radius: 45 * escalaEdad,
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : null,
                child: user?.photoURL == null
                    ? Icon(
                        Icons.person,
                        size: 50 * escalaEdad,
                      )
                    : null,
              ),
              SizedBox(height: 16 * escalaEdad),
              Text(
                user?.displayName ?? 'Usuario',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22 * escalaEdad,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6 * escalaEdad),
              Text(
                user?.email ?? 'Sin correo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15 * escalaEdad,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18 * escalaEdad),
        _tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuración de accesibilidad',
                style: TextStyle(
                  fontSize: 20 * escalaEdad,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12 * escalaEdad),
              ListTile(
                leading: Icon(
                  Icons.visibility,
                  size: 28 * escalaEdad,
                ),
                title: Text(
                  'Rango de edad',
                  style: TextStyle(
                    fontSize: 17 * escalaEdad,
                  ),
                ),
                subtitle: Text(
                  widget.rangoEdad,
                  style: TextStyle(
                    fontSize: 15 * escalaEdad,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.dark_mode,
                  size: 28 * escalaEdad,
                ),
                title: Text(
                  'Modo claro / oscuro',
                  style: TextStyle(
                    fontSize: 17 * escalaEdad,
                  ),
                ),
                subtitle: Text(
                  'Se adapta automáticamente al teléfono',
                  style: TextStyle(
                    fontSize: 15 * escalaEdad,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 18 * escalaEdad),
        SizedBox(
          height: 58 * escalaEdad,
          child: OutlinedButton.icon(
            onPressed: () async {
              await AuthService().cerrarSesion();

              if (!mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: Text(
              'Cerrar sesión',
              style: TextStyle(
                fontSize: 17 * escalaEdad,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _medicamentoCard(
    Medicamento medicamento, {
    VoidCallback? onDelete,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 12 * escalaEdad),
      child: Padding(
        padding: EdgeInsets.all(12 * escalaEdad),
        child: Row(
          children: [
            Icon(
              Icons.medication,
              size: 34 * escalaEdad,
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(width: 12 * escalaEdad),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicamento.nombre,
                    style: TextStyle(
                      fontSize: 19 * escalaEdad,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6 * escalaEdad),
                  Text(
                    '${medicamento.cantidad} ${medicamento.tipoDosis}',
                    style: TextStyle(
                      fontSize: 15 * escalaEdad,
                    ),
                  ),
                  Text(
                    'Días: ${medicamento.dias.join(", ")}',
                    style: TextStyle(
                      fontSize: 15 * escalaEdad,
                    ),
                  ),
                  Text(
                    'Horas: ${medicamento.horas.join(", ")}',
                    style: TextStyle(
                      fontSize: 15 * escalaEdad,
                    ),
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete,
                  size: 28 * escalaEdad,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tarjeta({
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(18 * escalaEdad),
        child: child,
      ),
    );
  }
}