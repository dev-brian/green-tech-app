import '../config/variable_config.dart';
import '../models/export_range.dart';
import '../models/zone_status.dart';

/// CSV de una zona y un rango (HU-M07). Una fila por punto. La columna
/// `resolucion` dice si es la lectura de cada minuto o el promedio de una
/// hora; en ese último caso vienen también el mínimo y el máximo.
String historyToCsv(ExportData datos) {
  // El BOM al inicio hace que Excel lea bien los acentos.
  final b = StringBuffer('\uFEFF');
  b.writeln('zona,variable,fecha_hora,resolucion,valor,minimo,maximo');
  final resolucion = datos.range.resolution.csv;
  for (final v in HydroVariable.values) {
    for (final p in datos[v]) {
      b.writeln([
        _celda(datos.zoneId),
        _celda(v.spec.label),
        p.time.toIso8601String(),
        resolucion,
        p.value,
        p.min ?? '',
        p.max ?? '',
      ].join(','));
    }
  }
  return b.toString();
}

String _celda(String s) =>
    s.contains(',') || s.contains('"') ? '"${s.replaceAll('"', '""')}"' : s;
