import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_name.dart';
import 'package:tournee_calendriers/domain/street_coverage/outside_street.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/outside_document_mapper.dart';

import '../../../domain/sector/sector_fixtures.dart';
import '../../../support/results.dart';

final _setAt = DateTime.utc(2026, 12, 12, 9);

Map<String, Object?> _stored({
  Object? name = 'Rue Pasteur',
  Object? commune = 'Villefranche-sur-Saône',
  Object? by = 'uid-lea',
  Object? at,
}) => {
  'name': name,
  'commune': commune,
  'setBy': by,
  'setAt': at ?? Timestamp.fromDate(_setAt),
};

void main() {
  group('outsideDocument', () {
    test('should hold the name, the commune, who and the server\'s time', () {
      final document = outsideDocument(
        name: valueOf(StreetName.create('Rue Pasteur')),
        commune: 'Villefranche-sur-Saône',
        by: samId,
      );

      expect(document.keys, ['name', 'commune', 'setBy', 'setAt']);
      expect(document['name'], 'Rue Pasteur');
      expect(document['commune'], 'Villefranche-sur-Saône');
      expect(document['setBy'], 'uid-sam');
      expect(document['setAt'], FieldValue.serverTimestamp());
    });
  });

  group('outsideStreetFrom', () {
    test('should read the street, named after its admin', () {
      expect(
        outsideStreetFrom('69264_0100', _stored(), setter: {'name': 'Léa'}),
        OutsideStreet(
          id: BanStreetId('69264_0100'),
          name: valueOf(StreetName.create('Rue Pasteur')),
          commune: 'Villefranche-sur-Saône',
          setBy: leaId,
          setAt: _setAt,
          setByName: nameOf('Léa'),
        ),
      );
    });

    test('should name nobody without an admin document, or with a name the '
        'app does not take', () {
      expect(outsideStreetFrom('69264_0100', _stored()).setByName, isNull);
      expect(
        outsideStreetFrom(
          '69264_0100',
          _stored(),
          setter: {'name': '   '},
        ).setByName,
        isNull,
      );
      expect(
        outsideStreetFrom(
          '69264_0100',
          _stored(),
          setter: {'name': 3},
        ).setByName,
        isNull,
      );
    });

    test('should trim the commune', () {
      expect(
        outsideStreetFrom(
          '69264_0100',
          _stored(commune: ' Villefranche-sur-Saône '),
        ).commune,
        'Villefranche-sur-Saône',
      );
    });

    test('should refuse a document the app does not write', () {
      for (final data in [
        _stored(name: 3),
        _stored(name: '  '),
        _stored(commune: '  '),
        _stored(commune: null),
        _stored(by: ''),
        _stored(by: 4),
        _stored(at: 'hier'),
        <String, Object?>{'name': 'Rue Pasteur'},
      ]) {
        expect(
          () => outsideStreetFrom('69264_0100', data),
          throwsFormatException,
          reason: '$data',
        );
      }
      expect(() => outsideStreetFrom(' ', _stored()), throwsFormatException);
    });
  });

  group('outsideSetterOf', () {
    test('should give who set the street aside', () {
      expect(outsideSetterOf(_stored()), leaId);
    });

    test('should give nobody when it is not readable', () {
      expect(outsideSetterOf(_stored(by: ' ')), isNull);
      expect(outsideSetterOf(_stored(by: 3)), isNull);
      expect(outsideSetterOf(const {}), isNull);
    });
  });
}
