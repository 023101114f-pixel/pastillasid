import 'package:flutter/material.dart';
import '../models/medicamento.dart';
import '../services/medicamento_service.dart';
import '../services/notification_service.dart';

class AddMedicamentoScreen extends StatefulWidget {
  const AddMedicamentoScreen({super.key});

  @override
  State<AddMedicamentoScreen> createState() => _AddMedicamentoScreenState();
}

class _AddMedicamentoScreenState extends State<AddMedicamentoScreen> {
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController cantidadController = TextEditingController();

  final List<String> diasSemana = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  final List<String> diasSeleccionados = [];

  final List<String> tiposDosis = [
    'Píldora',
    'Cuchara',
    'Gotas',
    'Mililitros',
    'Cápsula',
    'Tableta',
    'Jarabe',
  ];

  String tipoSeleccionado = 'Píldora';

  final List<TimeOfDay> horasSeleccionadas = [
    const TimeOfDay(hour: 8, minute: 0),
  ];

  @override
  void dispose() {
    nombreController.dispose();
    cantidadController.dispose();
    super.dispose();
  }

  String formatearHora(TimeOfDay hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> agregarHora() async {
    final TimeOfDay? nuevaHora = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );

    if (nuevaHora != null) {
      setState(() {
        horasSeleccionadas.add(nuevaHora);
      });
    }
  }

  void eliminarHora(int index) {
    if (horasSeleccionadas.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe existir al menos una hora de toma')),
      );
      return;
    }

    setState(() {
      horasSeleccionadas.removeAt(index);
    });
  }

  void seleccionarTodos() {
    setState(() {
      diasSeleccionados.clear();
      diasSeleccionados.addAll(diasSemana);
    });
  }

  void guardarMedicamento() {
    final nombre = nombreController.text.trim();
    final cantidad = cantidadController.text.trim();

    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa el nombre del medicamento')),
      );
      return;
    }

    if (cantidad.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa la cantidad de la dosis')),
      );
      return;
    }

    if (diasSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un día')),
      );
      return;
    }

    final medicamento = Medicamento(
      nombre: nombre,
      tipoDosis: tipoSeleccionado,
      cantidad: cantidad,
      dias: List.from(diasSeleccionados),
      horas: horasSeleccionadas.map(formatearHora).toList(),
    );

    MedicamentoService.agregarMedicamento(medicamento);
    for (int i = 0; i < medicamento.horas.length; i++) {
      final id = DateTime.now().millisecondsSinceEpoch.remainder(100000) + i;

      NotificationService.instancia.programarToma(
        id: id,
        nombreMedicamento: medicamento.nombre,
        dosis: '${medicamento.cantidad} ${medicamento.tipoDosis}',
        hora: medicamento.horas[i],
      );
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool esModoOscuro = Theme.of(context).brightness == Brightness.dark;
    final Color fondoTarjeta = esModoOscuro
        ? const Color(0xFF1E1E1E)
        : Colors.white;
    final Color fondoSuave = esModoOscuro
        ? const Color(0xFF2C2C2C)
        : const Color(0xFFFFD6CC);

    return Scaffold(
      appBar: AppBar(title: const Text('Añadir Medicamento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: fondoTarjeta,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: nombreController,
                    decoration: InputDecoration(
                      labelText: 'Nombre del medicamento',
                      hintText: 'Ejemplo: Paracetamol',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: tipoSeleccionado,
                    decoration: InputDecoration(
                      labelText: 'Tipo de toma',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: tiposDosis.map((tipo) {
                      return DropdownMenuItem(value: tipo, child: Text(tipo));
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          tipoSeleccionado = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: cantidadController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Cantidad',
                      hintText: tipoSeleccionado == 'Cuchara'
                          ? 'Ejemplo: 1 cucharada'
                          : tipoSeleccionado == 'Mililitros'
                          ? 'Ejemplo: 5 ml'
                          : 'Ejemplo: 1',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: fondoTarjeta,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Días de la semana',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: diasSemana.map((dia) {
                      final seleccionado = diasSeleccionados.contains(dia);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (seleccionado) {
                              diasSeleccionados.remove(dia);
                            } else {
                              diasSeleccionados.add(dia);
                            }
                          });
                        },
                        child: CircleAvatar(
                          backgroundColor: seleccionado
                              ? Theme.of(context).colorScheme.primary
                              : fondoSuave,
                          child: Text(
                            dia,
                            style: TextStyle(
                              color: seleccionado
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: seleccionarTodos,
                      child: const Text('Seleccionar todos'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: fondoTarjeta,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Horas de toma',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),

                  ...horasSeleccionadas.asMap().entries.map((entry) {
                    final index = entry.key;
                    final hora = entry.value;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: fondoSuave,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              formatearHora(hora),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => eliminarHora(index),
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
                    );
                  }),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: agregarHora,
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar otra hora'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: guardarMedicamento,
                child: const Text(
                  'Guardar medicamento',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
