// lib/models/incidencia.dart

class Incidencia {
  // 1. ATRIBUTOS DE LA CLASE
  // Definimos de forma estricta los tipos de datos basándonos en tu 'IncidenciaInterface' de Angular.
  final int id;
  final String fecha;
  final int alumnoId;
  final String alumnoNombre;
  final String numeroControl;
  final String carreraNombre;
  final String tipoParticipacion;
  final String horaAsistencia;
  final int tipoIncidenciaId;
  final String tipoIncidencia;

  // El signo '?' indica que estos campos son opcionales y aceptan nulos (null) de tu API.
  final String? horaEntrada;
  final String? horaSalida;
  final String? proyectoNombre;
  final String? docenteResponsable;
  final String? horaEntradaEsperada;
  final String? horaSalidaEsperada;

  // 2. EL CONSTRUCTOR CON PARÁMETROS NOMBRADOS
  // 'required' obliga a que el dato exista al crear el objeto.
  Incidencia({
    required this.id,
    required this.fecha,
    required this.alumnoId,
    required this.alumnoNombre,
    required this.numeroControl,
    required this.carreraNombre,
    required this.tipoParticipacion,
    required this.horaAsistencia,
    required this.tipoIncidenciaId,
    required this.tipoIncidencia,
    this.horaEntrada,
    this.horaSalida,
    this.proyectoNombre,
    this.docenteResponsable,
    this.horaEntradaEsperada,
    this.horaSalidaEsperada,
  });

  // 3. CONSTRUCTOR FACTORY (EL DESERIALIZADOR JSON)
  // Como Dart es un lenguaje fuertemente tipado (a diferencia de JavaScript/TypeScript),
  // no puedes simplemente "castear" un objeto JSON plano. Necesitamos mapear propiedad por propiedad.
  factory Incidencia.fromJson(Map<String, dynamic> json) {
    return Incidencia(
      id: json['id'] as int,
      fecha: json['fecha'] as String,
      alumnoId: json['alumnoId'] as int,
      alumnoNombre: json['alumnoNombre'] as String,
      numeroControl: json['numeroControl'] as String,
      carreraNombre: json['carreraNombre'] as String,

      // El controlador asigna el nombre del TipoIncidencia en este campo de texto
      tipoIncidencia: json['tipoIncidencia'] as String,
      tipoIncidenciaId:
          0, // Le ponemos 0 por defecto ya que el DTO no lo incluye en el listado
      // Mapeamos las horas como Strings opcionales de forma segura
      horaAsistencia:
          (json['horaEntrada'] ?? json['horaSalida'] ?? '--:--') as String,
      horaEntrada: json['horaEntrada'] as String?,
      horaSalida: json['horaSalida'] as String?,
      horaEntradaEsperada: json['horaEntradaEsperada'] as String?,
      horaSalidaEsperada: json['horaSalidaEsperada'] as String?,

      // Si el DTO no encuentra datos, el controlador manda "N/A" o "Sin asignar" directamente
      proyectoNombre: json['proyectoNombre'] as String,
      docenteResponsable: json['docenteResponsable'] as String,
      tipoParticipacion: json['tipoParticipacion'] as String,
    );
  }
}
