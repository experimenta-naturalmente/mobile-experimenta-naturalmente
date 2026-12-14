import 'package:flutter_test/flutter_test.dart';
import 'package:turismo_rural_frontend/core/data/models/coordinates.dart';
import 'package:turismo_rural_frontend/core/data/models/opening_hours.dart';
import 'package:turismo_rural_frontend/core/utils/opening_hours_format.dart';

void main() {
  final saturday = DateTime(2026, 12, 12);
  final sunday = DateTime(2026, 12, 13);

  final hours = [
    OpeningHours(dayOfWeek: 'saturday', openingHour: '14:00', closingHour: '18:00'),
    OpeningHours(dayOfWeek: 'saturday', openingHour: '09:00', closingHour: '12:00'),
    OpeningHours(dayOfWeek: 'monday', openingHour: '08:00', closingHour: '22:00'),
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

  test('distância entre coordenadas', () {
    const centro = Coordinates(-29.4481, -50.5836);
    const cerritoDoOuro = Coordinates(-29.4800, -50.5500);
    expect(centro.distanceInKmTo(cerritoDoOuro), closeTo(4.8, 0.3));
  });
}
