import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalificacionesScreen extends StatefulWidget {
  const CalificacionesScreen({super.key});

  @override
  State<CalificacionesScreen> createState() => _CalificacionesScreenState();
}

class _CalificacionesScreenState extends State<CalificacionesScreen> {
  final _formKey = GlobalKey<FormState>();

  final List<String> estudiantes = [
    'Francis Buele',
    'Alex Malla',
    'Jose Padilla',
    'Fernando Medina',
    'Peter Avila',
  ];

  static double porcentajeSeguimiento = 0.3;
  static double porcentajeExamen = 0.2;

  String? estudianteSeleccionado;
  DateTime? fechaSeleccionada;

  double seguimiento1 = 0;
  double examen1 = 0;
  double seguimiento2 = 0;
  double examen2 = 0;

  double parcial1 = 0;
  double parcial2 = 0;
  double notaFinal = 0;
  String estado = "";

  double calcularParcial(double notaSeguimiento, double notaExamen) {
    return (notaSeguimiento * porcentajeSeguimiento) +
        (notaExamen * porcentajeExamen);
  }

  void calcularNotas() {
    parcial1 = calcularParcial(seguimiento1, examen1);
    parcial2 = calcularParcial(seguimiento2, examen2);
    notaFinal = parcial1 + parcial2;

    if (notaFinal >= 7) {
      estado = "APROBADO";
    } else if (notaFinal >= 5 && notaFinal <= 6.9) {
      estado = "COMPLEMENTARIO";
    } else {
      estado = "REPROBADO";
    }
    setState(() {});
  }

  Future<void> seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => fechaSeleccionada = picked);
  }

  Widget _campoNota(String label, Function(double) onChanged) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Ingrese una nota';

        final num? val = num.tryParse(value);
        if (val == null || val < 0 || val > 10) {
          return 'Valor fuera de rango (0-10)';
        }

        return null;
      },
      onChanged: (value) {
        final num? val = num.tryParse(value);
        if (val != null && val >= 0 && val <= 10) {
          onChanged(val.toDouble());
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: _CustomAppBar()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Estudiante",
                  border: OutlineInputBorder(),
                ),
                items: estudiantes
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                initialValue: estudianteSeleccionado,
                onChanged: (value) =>
                    setState(() => estudianteSeleccionado = value),
                validator: (value) =>
                    value == null ? 'Seleccione un estudiante' : null,
              ),
              const SizedBox(height: 20),
              const Text(
                "Primer Parcial",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _campoNota("Nota Seguimiento 1 (0.3)", (v) => seguimiento1 = v),
              const SizedBox(height: 10),
              _campoNota("Examen 1 (0.2)", (v) => examen1 = v),

              const Divider(height: 30),
              const Text(
                "Segundo Parcial",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _campoNota("Nota Seguimiento 2 (0.3)", (v) => seguimiento2 = v),
              const SizedBox(height: 10),
              _campoNota("Examen 2 (0.2)", (v) => examen2 = v),

              const Divider(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    fechaSeleccionada == null
                        ? 'Fecha: no seleccionada'
                        : 'Fecha: ${DateFormat('dd/MM/yyyy').format(fechaSeleccionada!)}',
                  ),
                  ElevatedButton(
                    onPressed: seleccionarFecha,
                    child: const Text('Seleccionar Fecha'),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.calculate),
                  label: const Text("Calcular Nota Final"),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) calcularNotas();
                  },
                ),
              ),

              const SizedBox(height: 30),
              if (notaFinal > 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: estado == "APROBADO"
                        ? Colors.green[100]
                        : estado == "COMPLEMENTARIO"
                        ? Colors.orange[100]
                        : Colors.red[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text("Parcial 1: ${parcial1.toStringAsFixed(2)}"),
                      Text("Parcial 2: ${parcial2.toStringAsFixed(2)}"),
                      Text(
                        "Nota Final: ${notaFinal.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        "Estado: $estado",
                        style: TextStyle(
                          color: estado == "APROBADO"
                              ? Colors.green
                              : estado == "COMPLEMENTARIO"
                              ? Colors.orange
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomAppBar extends StatelessWidget {
  const _CustomAppBar();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: const Text(
        'Sistema de Calificaciones UISRAEL',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
