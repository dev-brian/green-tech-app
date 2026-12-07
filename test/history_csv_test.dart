import 'package:flutter_test/flutter_test.dart';
import 'package:greentech_app/config/variable_config.dart';
import 'package:greentech_app/models/export_range.dart';
import 'package:greentech_app/models/history.dart';
import 'package:greentech_app/models/zone_status.dart';
import 'package:greentech_app/services/history_csv.dart';

ExportData _datos(ExportRange r, List<HistoryPoint> puntos) => ExportData(
      zoneId: 'zona-1',
      range: r,
      series: {HydroVariable.ph: puntos},
    );

/// Líneas del CSV sin `trim()`, que también borraría el BOM del inicio.
List<String> _lineas(String csv) =>
    csv.split('\n').where((l) => l.isNotEmpty).toList();

void main() {
  final t = DateTime.utc(2026, 12, 1, 10);
  final etiquetaPh = HydroVariable.ph.spec.label;

  test('el encabezado trae la columna de resolución', () {
    final csv = historyToCsv(_datos(ExportRange.h24, [HistoryPoint(t, 6.1)]));
    expect(_lineas(csv).first,
        '\uFEFFzona,variable,fecha_hora,resolucion,valor,minimo,maximo');
  });

  for (final r in ExportRange.values) {
    test('${r.name}: marca la resolución ${r.resolution.csv}', () {
      final csv = historyToCsv(_datos(r, [HistoryPoint(t, 6.1)]));
      final fila = _lineas(csv)[1].split(',');
      expect(fila[0], 'zona-1');
      expect(fila[1], etiquetaPh);
      expect(fila[3], r.resolution.csv);
    });
  }

  test('por minuto: sin mínimo ni máximo', () {
    final csv = historyToCsv(_datos(ExportRange.d7, [HistoryPoint(t, 6.1)]));
    expect(_lineas(csv)[1], endsWith('minuto,6.1,,'));
  });

  test('por hora: incluye mínimo y máximo', () {
    final csv = historyToCsv(
        _datos(ExportRange.ciclo, [HistoryPoint(t, 6.0, min: 5.8, max: 6.2)]));
    expect(_lineas(csv)[1], endsWith('promedio_hora,6.0,5.8,6.2'));
  });

  test('una fila por punto y solo los puntos recibidos', () {
    final csv = historyToCsv(_datos(ExportRange.d30, [
      HistoryPoint(t, 6.0),
      HistoryPoint(t.add(const Duration(hours: 1)), 6.1),
      HistoryPoint(t.add(const Duration(hours: 2)), 6.2),
    ]));
    expect(_lineas(csv).length, 4); // encabezado + 3 filas
  });

  test('empieza con BOM para que Excel lea los acentos', () {
    final csv = historyToCsv(_datos(ExportRange.h24, const []));
    expect(csv.startsWith('\uFEFF'), isTrue);
  });
}
