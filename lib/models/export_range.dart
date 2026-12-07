import 'history.dart';
import 'zone_status.dart';

/// Granularidad de los datos exportados.
enum ExportResolution {
  minuto('minuto'),
  promedioHora('promedio_hora');

  const ExportResolution(this.csv);

  /// Texto de la columna `resolucion` del CSV.
  final String csv;
}

/// Rangos de la exportación a CSV. Va aparte de [HistoryRange] para no
/// cambiar los botones ni los ejes de la gráfica.
enum ExportRange {
  h24('24 h', Duration(hours: 24), ExportResolution.minuto),
  d7('7 días', Duration(days: 7), ExportResolution.minuto),
  d30('30 días', Duration(days: 30), ExportResolution.promedioHora),
  ciclo('Ciclo completo (120 días)', Duration(days: 120),
      ExportResolution.promedioHora);

  const ExportRange(this.label, this.duration, this.resolution);

  final String label;
  final Duration duration;
  final ExportResolution resolution;
}

/// Datos de una zona listos para exportar, sin agrupar.
class ExportData {
  final String zoneId;
  final ExportRange range;
  final Map<HydroVariable, List<HistoryPoint>> series;

  /// true si la consulta llegó al tope y faltan los datos más recientes.
  final bool truncado;

  const ExportData({
    required this.zoneId,
    required this.range,
    required this.series,
    this.truncado = false,
  });

  List<HistoryPoint> operator [](HydroVariable v) => series[v] ?? const [];

  bool get isEmpty => series.values.every((s) => s.isEmpty);
}
