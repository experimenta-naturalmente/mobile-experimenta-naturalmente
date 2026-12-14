import 'package:turismo_rural_frontend/core/data/models/opening_hours.dart';

const _weekdayKeys = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

const _weekdayNames = [
  'segunda',
  'terça',
  'quarta',
  'quinta',
  'sexta',
  'sábado',
  'domingo',
];

String _formatHour(String hour) {
  final trimmed = hour.trim();
  return trimmed.length == 5 && trimmed.startsWith('0')
      ? trimmed.substring(1)
      : trimmed;
}

/// Ex.: "Hoje - sábado - aberto das 9:00 às 12:00" ou "Não abre hoje".
/// Retorna `null` quando a experiência não tem horários cadastrados.
String? todayOpeningHoursLabel(List<OpeningHours> openingHours, DateTime now) {
  if (openingHours.isEmpty) {
    return null;
  }
  final index = now.weekday - 1;
  final ranges = openingHours
      .where(
        (o) =>
            o.dayOfWeek.toLowerCase() == _weekdayKeys[index] &&
            o.openingHour.trim().isNotEmpty &&
            o.closingHour.trim().isNotEmpty,
      )
      .toList()
    ..sort((a, b) => a.openingHour.compareTo(b.openingHour));

  if (ranges.isEmpty) {
    return 'Não abre hoje';
  }
  final hours = ranges
      .map(
        (o) => '${_formatHour(o.openingHour)} às ${_formatHour(o.closingHour)}',
      )
      .join(' e das ');
  return 'Hoje - ${_weekdayNames[index]} - aberto das $hours';
}
