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

const _weekdayLabels = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

const _weekdayShortLabels = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

String _formatHour(String hour) {
  final trimmed = hour.trim();
  return trimmed.length == 5 && trimmed.startsWith('0')
      ? trimmed.substring(1)
      : trimmed;
}

String _rangeLabel(OpeningHours hour) =>
    '${hour.openingHour} - ${hour.closingHour}';

int? _weekdayIndex(String dayOfWeek) {
  final index = _weekdayKeys.indexOf(dayOfWeek.toLowerCase());
  return index >= 0 ? index : null;
}

String _dayLabel(String dayOfWeek, {required bool short}) {
  final index = _weekdayIndex(dayOfWeek);
  if (index != null) {
    return short ? _weekdayShortLabels[index] : _weekdayLabels[index];
  }
  if (dayOfWeek.toLowerCase() == 'holiday') {
    return 'Feriados';
  }
  return dayOfWeek;
}

/// Agrupa dias consecutivos com o mesmo horário em uma linha.
/// Ex.: "Segunda a Domingo: 08:00 - 19:00"
List<String> groupedOpeningHoursLabels(List<OpeningHours> openingHours) {
  if (openingHours.isEmpty) {
    return const [];
  }

  final byDay = <String, List<OpeningHours>>{};
  for (final hour in openingHours) {
    final day = hour.dayOfWeek.toLowerCase();
    byDay.putIfAbsent(day, () => []).add(hour);
  }

  for (final ranges in byDay.values) {
    ranges.sort((a, b) => a.openingHour.compareTo(b.openingHour));
  }

  final orderedDays = [
    ..._weekdayKeys.where(byDay.containsKey),
    if (byDay.containsKey('holiday')) 'holiday',
  ];

  final labels = <String>[];
  var start = 0;
  while (start < orderedDays.length) {
    final startDay = orderedDays[start];
    final startSignature = byDay[startDay]!.map(_rangeLabel).join(' e ');
    var end = start;

    while (end + 1 < orderedDays.length) {
      final nextDay = orderedDays[end + 1];
      final startIndex = _weekdayIndex(startDay);
      final endIndex = _weekdayIndex(orderedDays[end]);
      final nextIndex = _weekdayIndex(nextDay);
      final sameHours =
          byDay[nextDay]!.map(_rangeLabel).join(' e ') == startSignature;
      final consecutive = startIndex != null &&
          endIndex != null &&
          nextIndex != null &&
          nextIndex == endIndex + 1;

      if (!sameHours || !consecutive) {
        break;
      }
      end++;
    }

    final hoursText = startSignature;
    if (start == end) {
      labels.add('${_dayLabel(startDay, short: false)}: $hoursText');
    } else {
      labels.add(
        '${_dayLabel(startDay, short: true)} a ${_dayLabel(orderedDays[end], short: true)}: $hoursText',
      );
    }
    start = end + 1;
  }

  return labels;
}

/// Ex.: "08:00" -> "8h", "08:30" -> "8h30".
String _shortHour(String hour) {
  final parts = hour.trim().split(':');
  final hours = int.tryParse(parts.first);
  if (hours == null) {
    return hour.trim();
  }
  final minutes = parts.length > 1 ? parts[1] : '00';
  return minutes == '00' ? '${hours}h' : '${hours}h$minutes';
}

/// Uma linha por dia da semana, ex.: "Segunda - 8h às 20h".
/// Dias sem horário aparecem como "Fechado".
/// Retorna lista vazia quando a experiência não tem horários cadastrados.
List<String> dailyOpeningHoursLabels(List<OpeningHours> openingHours) {
  if (openingHours.isEmpty) {
    return const [];
  }

  String label(String dayKey, String dayName) {
    final ranges = openingHours
        .where((o) => o.dayOfWeek.toLowerCase() == dayKey)
        .toList()
      ..sort((a, b) => a.openingHour.compareTo(b.openingHour));
    final hours = ranges.isEmpty
        ? 'Fechado'
        : ranges
            .map(
              (o) =>
                  '${_shortHour(o.openingHour)} às ${_shortHour(o.closingHour)}',
            )
            .join(' e ');
    return '$dayName - $hours';
  }

  return [
    for (var i = 0; i < _weekdayKeys.length; i++)
      label(_weekdayKeys[i], _weekdayShortLabels[i]),
    if (openingHours.any((o) => o.dayOfWeek.toLowerCase() == 'holiday'))
      label('holiday', 'Feriados'),
  ];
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
