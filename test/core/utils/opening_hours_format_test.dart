import 'package:flutter_test/flutter_test.dart';
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';
import 'package:turismo_rural_frontend/core/data/models/opening_hours.dart';
import 'package:turismo_rural_frontend/core/utils/opening_hours_format.dart';

void main() {
  final saturday = DateTime(2026, 12, 12);
  final sunday = DateTime(2026, 12, 13);

  final hours = [
    OpeningHours(
        dayOfWeek: 'saturday', openingHour: '14:00', closingHour: '18:00'),
    OpeningHours(
        dayOfWeek: 'saturday', openingHour: '09:00', closingHour: '12:00'),
    OpeningHours(
        dayOfWeek: 'monday', openingHour: '08:00', closingHour: '22:00'),
  ];

  test('mostra os horários de hoje ordenados', () {
    expect(
      todayOpeningHoursLabel(hours, saturday),
      'Hoje - sábado - aberto das 9:00 às 12:00 e das 14:00 às 18:00',
    );
  });

  test('indica quando não abre hoje', () {
    expect(todayOpeningHoursLabel(hours, sunday), 'Não abre hoje');
  });

  test('sem horários cadastrados não mostra nada', () {
    expect(todayOpeningHoursLabel([], saturday), isNull);
  });

  test('agrupa dias consecutivos com o mesmo horário', () {
    final week = [
      for (final day in [
        'monday',
        'tuesday',
        'wednesday',
        'thursday',
        'friday',
        'saturday',
        'sunday',
      ])
        OpeningHours(
            dayOfWeek: day, openingHour: '08:00', closingHour: '19:00'),
    ];
    expect(
      groupedOpeningHoursLabels(week),
      ['Segunda a Domingo: 08:00 - 19:00'],
    );
  });

  test('mantém dias com horários diferentes em linhas separadas', () {
    final mixed = [
      OpeningHours(
          dayOfWeek: 'monday', openingHour: '08:00', closingHour: '18:00'),
      OpeningHours(
          dayOfWeek: 'tuesday', openingHour: '08:00', closingHour: '18:00'),
      OpeningHours(
          dayOfWeek: 'wednesday', openingHour: '08:00', closingHour: '18:00'),
      OpeningHours(
          dayOfWeek: 'thursday', openingHour: '08:00', closingHour: '18:00'),
      OpeningHours(
          dayOfWeek: 'friday', openingHour: '08:00', closingHour: '18:00'),
      OpeningHours(
          dayOfWeek: 'saturday', openingHour: '09:00', closingHour: '12:00'),
      OpeningHours(
          dayOfWeek: 'sunday', openingHour: '09:00', closingHour: '12:00'),
    ];
    expect(
      groupedOpeningHoursLabels(mixed),
      [
        'Segunda a Sexta: 08:00 - 18:00',
        'Sábado a Domingo: 09:00 - 12:00',
      ],
    );
  });

  test('lista um dia por linha com horário curto', () {
    expect(dailyOpeningHoursLabels(hours), [
      'Segunda - 8h às 22h',
      'Terça - Fechado',
      'Quarta - Fechado',
      'Quinta - Fechado',
      'Sexta - Fechado',
      'Sábado - 9h às 12h e 14h às 18h',
      'Domingo - Fechado',
    ]);
  });

  test('mantém os minutos quando não são exatos', () {
    final halfHour = [
      OpeningHours(
          dayOfWeek: 'friday', openingHour: '08:30', closingHour: '17:45'),
    ];
    expect(dailyOpeningHoursLabels(halfHour)[4], 'Sexta - 8h30 às 17h45');
  });

  test('sem horários cadastrados não lista dias', () {
    expect(dailyOpeningHoursLabels([]), isEmpty);
  });

  test('distância entre coordenadas', () {
    const centro = Coordinates(-29.4481, -50.5836);
    const cerritoDoOuro = Coordinates(-29.4800, -50.5500);
    expect(centro.distanceInKmTo(cerritoDoOuro), closeTo(4.8, 0.3));
  });
}
