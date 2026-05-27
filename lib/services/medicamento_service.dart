import '../models/medicamento.dart';

class MedicamentoService {
  static final List<Medicamento> _medicamentos = [];

  static List<Medicamento> obtenerMedicamentos() {
    return _medicamentos;
  }

  static void agregarMedicamento(Medicamento medicamento) {
    _medicamentos.add(medicamento);
  }

  static void eliminarMedicamento(int index) {
    _medicamentos.removeAt(index);
  }
}