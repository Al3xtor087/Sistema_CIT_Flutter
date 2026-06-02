// lib/services/incidencia_service.dart

import 'dart:convert'; // 1. Librería nativa para decodificar texto JSON
import 'package:http/http.dart' as http; // 2. Cliente HTTP con un alias corto
import '../models/incidencia.dart'; // 3. Importamos tu modelo recién creado

class IncidenciaService {
  // Ajustamos el puerto al 7241 y la versión v1 según tu controlador
  static const String baseUrl = 'https://localhost:7241/api/v1/incidencias/';

  Future<List<Incidencia>> getFiltrado({String? buscar, String? fecha}) async {
    try {
      final Map<String, String> queryParameters = {};

      if (buscar != null && buscar.isNotEmpty) {
        queryParameters['buscar'] = buscar;
      }
      // Tu API mapea este parámetro directo de la QueryString [FromQuery] string? fecha
      if (fecha != null && fecha.isNotEmpty) {
        queryParameters['fecha'] = fecha;
      }

      // Al unir 'baseUrl' con 'listado', la URL quedará:
      // http://localhost:7241/api/v1/incidencias/listado?fecha=2026-05-31
      final Uri urlCompleta = Uri.parse(
        '${baseUrl}listado',
      ).replace(queryParameters: queryParameters);

      print('🚀 URL ENVIADA A .NET: $urlCompleta');

      final response = await http.get(urlCompleta);

      // ... resto del código igual

      // 7. Validamos el código de estado del servidor (200 = OK)
      if (response.statusCode == 200) {
        // 8. Transformamos el texto plano (String) en una lista dinámica de mapas
        final List<dynamic> datosDecodificados = json.decode(response.body);

        // 9. Mapeamos cada mapa del JSON convirtiéndolo en un objeto de tipo Incidencia
        return datosDecodificados
            .map((item) => Incidencia.fromJson(item))
            .toList();
      } else {
        print('Error en el servidor de .NET: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      // Captura fallos de red directos (como si tu backend de .NET está apagado)
      print('Error de conexión en IncidenciaService: $e');
      return [];
    }
  }

  /// Método para justificar una incidencia (Cambia el TipoIncidenciaId a 5)
  Future<bool> justificarIncidencia(int id) async {
    try {
      // Tu endpoint de C# espera un [HttpPatch("{id}")]
      final Uri url = Uri.parse('$baseUrl$id');
      final response = await http.patch(url);

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Error al justificar en .NET: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error de red al justificar: $e');
      return false;
    }
  }

  /// Método para eliminar físicamente una incidencia
  Future<bool> eliminarIncidencia(int id) async {
    try {
      // Tu endpoint de C# espera un [HttpDelete("{id}")]
      final Uri url = Uri.parse('$baseUrl$id');
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Error al eliminar en .NET: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error de red al eliminar: $e');
      return false;
    }
  }
}
