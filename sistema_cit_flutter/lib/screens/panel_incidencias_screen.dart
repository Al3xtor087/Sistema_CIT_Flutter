// lib/screens/panel_incidencias_screen.dart

import 'package:flutter/material.dart';
import '../widgets/app_bar.dart';
import '../models/incidencia.dart'; // 1. Importamos el Modelo
import '../services/incidencia_service.dart'; // 2. Importamos el Servicio

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  // 3. INSTANCIAMOS EL SERVICIO
  final IncidenciaService _incidenciaService = IncidenciaService();

  // 4. ESTADOS LOCALES (Nuestras variables reactivas)
  List<Incidencia> _incidencias = []; // Aquí guardaremos las incidencias reales
  bool _estaCargando = true; // Para mostrar un spinner de carga (loading)

  DateTime _fechaSeleccionada = DateTime.now();

  @override
  // 5. EL EQUIVALENTE A ngOnInit() DE ANGULAR
  void initState() {
    super.initState();
    _cargarIncidencias(); // Disparámos la petición apenas abra la app
  }

  /// Método asíncrono para obtener los datos del servicio
  Future<void> _cargarIncidencias() async {
    setState(() {
      _estaCargando = true;
    });

    // Formateamos la fecha a formato YYYY-MM-DD de manera manual y limpia
    // Ej: 2026-05-31
    String fechaFormat =
        "${_fechaSeleccionada.year}-"
        "${_fechaSeleccionada.month.toString().padLeft(2, '0')}-"
        "${_fechaSeleccionada.day.toString().padLeft(2, '0')}";

    // Le pasamos el string de la fecha al método del servicio
    final datos = await _incidenciaService.getFiltrado(fecha: fechaFormat);

    setState(() {
      _incidencias = datos;
      _estaCargando = false;
    });
  }

  // 1. FUNCIÓN PARA DISPARAR LA JUSTIFICACIÓN
  Future<void> _ejecutarJustificar(int id, String nombreAlumno) async {
    setState(() {
      _estaCargando = true;
    });

    final exito = await _incidenciaService.justificarIncidencia(id);

    if (exito) {
      // Alerta flotante de éxito (SnackBar)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Incidencia de $nombreAlumno justificada con éxito 🎉'),
          backgroundColor: Colors.green,
        ),
      );
      _cargarIncidencias(); // Recargamos la lista desde el servidor para ver el cambio
    } else {
      setState(() {
        _estaCargando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo justificar la incidencia.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // 2. DIÁLOGO DE CONFIRMACIÓN ANTES DE ELIMINAR (Evita clicks accidentales)
  void _confirmarEliminar(int id, String nombreAlumno) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('¿Confirmar eliminación?'),
          content: Text(
            '¿Estás seguro de que deseas eliminar la incidencia de $nombreAlumno? Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context), // Cierra el diálogo sin hacer nada
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context); // Cierra el diálogo
                _ejecutarEliminar(id); // Ejecuta el borrado real
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  // 3. FUNCIÓN INTERNA QUE BORRA DE LA BASE DE DATOS
  Future<void> _ejecutarEliminar(int id) async {
    setState(() {
      _estaCargando = true;
    });

    final exito = await _incidenciaService.eliminarIncidencia(id);

    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incidencia eliminada correctamente.'),
          backgroundColor: Colors.black87,
        ),
      );
      _cargarIncidencias(); // Recargamos la lista limpia
    } else {
      setState(() {
        _estaCargando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al intentar eliminar la incidencia.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      // Conectamos la función _cargarIncidencias al botón de refrescar de tu AppBar
      appBar: AppBarInstitucional(
        titulo: "CIT - Incidencias",
        fechaSeleccionada:
            _fechaSeleccionada, // Pasa tu variable de estado local
        onRefresh: _cargarIncidencias,
        // Capturamos la nueva fecha que nos avienta la AppBar y actualizamos la pantalla
        onFechaCambiada: (nuevaFecha) {
          setState(() {
            _fechaSeleccionada = nuevaFecha; // Cambia el estado reactivo
          });
          _cargarIncidencias(); // Dispara de inmediato la petición GET a .NET Core
        },
      ),
      body: Column(
        children: [
          // Contenedor azul superior (Buscador)
          Container(
            color: const Color(0xFF1B396A),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(children: [_buildBarraBusqueda()]),
          ),

          // 6. CONTROL DE RENDERIZADO CONDICIONAL (Como un @if / @else en Angular)
          Expanded(
            child: _estaCargando
                ? const Center(
                    child: CircularProgressIndicator(),
                  ) // Si está cargando, muestra el spinner
                : _incidencias.isEmpty
                ? const Center(
                    child: Text('No se encontraron incidencias hoy.'),
                  ) // Si está vacío
                : _buildListaCards(), // Si hay datos, dibuja las tarjetas reales
          ),
        ],
      ),
    );
  }

  // 7. LISTADO DINÁMICO ACTUALIZADO
  Widget _buildListaCards() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      itemCount: _incidencias
          .length, // Ahora usa la longitud de la lista real de la API
      itemBuilder: (context, index) {
        final incidencia =
            _incidencias[index]; // Obtenemos el objeto Incidencia real
        return _buildTarjetaIndividual(incidencia);
      },
    );
  }

  // 8. TARJETA INDIVIDUAL ACTUALIZADA CON LOS DATOS DEL MODELO
  Widget _buildTarjetaIndividual(Incidencia incidencia) {
    // Seteamos el color según el tipo de incidencia real que viene del backend
    Color colorIndicador = Colors.grey;
    if (incidencia.tipoIncidencia == 'Retardo')
      colorIndicador = Colors.amber[700]!;
    if (incidencia.tipoIncidencia == 'Falta') colorIndicador = Colors.red[600]!;
    if (incidencia.tipoIncidencia == 'Salida Anticipada')
      colorIndicador = const Color(0xFF1B396A);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: colorIndicador, width: 5)),
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            childrenPadding: const EdgeInsets.all(14),
            backgroundColor: Colors.white,
            collapsedBackgroundColor: Colors.white,

            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1B396A).withOpacity(0.1),
              child: Text(
                incidencia.alumnoNombre[0], // Primera letra del nombre real
                style: const TextStyle(
                  color: Color(0xFF1B396A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              incidencia.alumnoNombre, // Nombre real de la API
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '${incidencia.numeroControl} • ${incidencia.horaAsistencia}', // Datos reales
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: colorIndicador.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                incidencia.tipoIncidencia,
                style: TextStyle(
                  color: colorIndicador,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            children: [
              const Divider(height: 1),
              const SizedBox(height: 10),

              // Detalles desplegables mapeados con el modelo real de .NET Core
              _buildRenglonDetalle('Carrera', incidencia.carreraNombre),
              _buildRenglonDetalle(
                'Proyecto',
                incidencia.proyectoNombre ?? 'Sin proyecto asignado',
              ),
              _buildRenglonDetalle(
                'Docente',
                incidencia.docenteResponsable ?? 'No asignado',
              ),
              _buildRenglonDetalle(
                'Horario Esperado',
                '${incidencia.horaEntradaEsperada ?? '--:--'} a ${incidencia.horaSalidaEsperada ?? '--:--'}',
              ),

              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // BOTÓN ELIMINAR MODIFICADO
                  OutlinedButton.icon(
                    onPressed: () => _confirmarEliminar(
                      incidencia.id,
                      incidencia.alumnoNombre,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text(
                      'Eliminar',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // BOTÓN JUSTIFICAR MODIFICADO
                  ElevatedButton.icon(
                    onPressed: () => _ejecutarJustificar(
                      incidencia.id,
                      incidencia.alumnoNombre,
                    ),
                    icon: const Icon(Icons.shield_outlined, size: 16),
                    label: const Text(
                      'Justificar',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRenglonDetalle(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$etiqueta: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarraBusqueda() {
    return TextField(
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        hintText: 'Buscar alumno o No. Control...',
        hintStyle: TextStyle(color: Colors.grey[500]),
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
