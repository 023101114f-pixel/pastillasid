import 'package:flutter/material.dart';
import '../models/medicamento.dart';
import '../services/medicamento_service.dart';

class AddMedicamentoScreen extends StatefulWidget {
  const AddMedicamentoScreen({super.key});

  @override
  State<AddMedicamentoScreen> createState() => _AddMedicamentoScreenState();
}

class _AddMedicamentoScreenState extends State<AddMedicamentoScreen> {
  final TextEditingController nombreController = TextEditingController();

  final List<String> diasSemana = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  final List<String> diasSeleccionados = [];

  TimeOfDay horaSeleccionada = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    nombreController.dispose();
    super.dispose();
  }

  Future<void> seleccionarHora() async {
    final TimeOfDay? nuevaHora = await showTimePicker(
      context: context,
      initialTime: horaSeleccionada,
    );

    if (nuevaHora != null) {
      setState(() {
        horaSeleccionada = nuevaHora;
      });
    }
  }

  String obtenerHoraFormateada() {
    final hora = horaSeleccionada.hour.toString().padLeft(2, '0');
    final minuto = horaSeleccionada.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }

  void seleccionarTodos() {
    setState(() {
      diasSeleccionados.clear();
      diasSeleccionados.addAll(diasSemana);
    });
  }

  void guardarMedicamento() {
    final nombre = nombreController.text.trim();

    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa el nombre del medicamento'),
        ),
      );
      return;
    }

    if (diasSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona al menos un día'),
        ),
      );
      return;
    }

    final medicamento = Medicamento(
      nombre: nombre,
      dias: List.from(diasSeleccionados),
      hora: obtenerHoraFormateada(),
    );

    MedicamentoService.agregarMedicamento(medicamento);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFD6CC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3F05),
        foregroundColor: Colors.white,
        title: const Text('Añadir Medicamento'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextField(
                controller: nombreController,
                decoration: InputDecoration(
                  labelText: 'Nombre del medicamento',
                  hintText: 'Ejemplo: Paracetamol',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Días de la semana',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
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
                              ? const Color(0xFF8B3F05)
                              : const Color(0xFFFFD6CC),
                          child: Text(
                            dia,
                            style: TextStyle(
                              color: seleccionado ? Colors.white : Colors.black,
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
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA94F2A),
                        foregroundColor: Colors.white,
                      ),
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Horario',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: seleccionarHora,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD6CC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        obtenerHoraFormateada(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B3F05),
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Guardar medicamento',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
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