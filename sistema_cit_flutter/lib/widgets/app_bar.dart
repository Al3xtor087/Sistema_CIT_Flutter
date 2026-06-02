// lib/widgets/app_bar.dart

import 'package:flutter/material.dart';

class AppBarInstitucional extends StatelessWidget implements PreferredSizeWidget {
  final String titulo;
  final VoidCallback? onRefresh;
  
  // 1. NUEVOS PARÁMETROS: Recibimos la fecha actual y la función de retorno
  final DateTime fechaSeleccionada;
  final ValueChanged<DateTime> onFechaCambiada;

  const AppBarInstitucional({
    super.key,
    required this.titulo,
    required this.fechaSeleccionada, // Obligatorio saber qué fecha pintar
    required this.onFechaCambiada,   // Obligatoria la función para avisar al padre
    this.onRefresh,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // Formateamos rápidamente la fecha para mostrarla de forma limpia en un botón (ej: "31/5")
    String fechaTexto = "${fechaSeleccionada.day}/${fechaSeleccionada.month}";

    return AppBar(
      backgroundColor: const Color(0xFF1B396A),
      foregroundColor: Colors.white,
      elevation: 0,
      title: Text(
        titulo,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          letterSpacing: 0.5,
        ),
      ),
      
      // 2. SECCIÓN DE ACCIONES (Lado derecho de la barra)
      actions: [
        // BOTÓN INTERACTIVO DE CALENDARIO
        TextButton.icon(
          onPressed: () => _abrirCalendario(context), // Llama a la función interna
          icon: const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 20),
          label: Text(
            fechaTexto,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
        
        // Botón de refrescar que ya tenías
        if (onRefresh != null)
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sincronizar',
            onPressed: onRefresh,
          ),
      ],
    );
  }

  // 3. MÉTODO INTERNO PARA DESPLEGAR EL DATEPICKER NATIVO
  Future<void> _abrirCalendario(BuildContext context) async {
    final DateTime? fechaEscogida = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(), // No permite seleccionar fechas futuras
      
      // Estilos del calendario institucional
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1B396A), // Encabezado azul
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    // 4. EMITIR EL EVENTO AL COMPONENTE PADRE (Igual que un emitter.emit en Angular)
    if (fechaEscogida != null && fechaEscogida != fechaSeleccionada) {
      onFechaCambiada(fechaEscogida); // Dispara la función que le pasamos por parámetro
    }
  }
}