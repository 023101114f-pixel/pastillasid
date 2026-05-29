class Medicamento {
  final String nombre;
  final String tipoDosis;
  final String cantidad;
  final List<String> dias;
  final List<String> horas;

  Medicamento({
    required this.nombre,
    required this.tipoDosis,
    required this.cantidad,
    required this.dias,
    required this.horas,
  });
}
