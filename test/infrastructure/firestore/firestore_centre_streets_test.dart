// What an admin's phone reads and writes of another secteur's streets when
// organising a CS (#178, PLAN §5.22), against an in-memory Firestore
// (fake_cloud_firestore, PLAN §11). What the security rules accept of it is
// tested in the emulator (firebase/test/street_moves.test.mjs).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:tournee_calendriers/application/ports/centre_streets.dart';
import 'package:tournee_calendriers/application/ports/sector_directory.dart';
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_number.dart';
import 'package:tournee_calendriers/domain/street/house.dart';
import 'package:tournee_calendriers/domain/street/house_number.dart';
import 'package:tournee_calendriers/domain/street/sector_part.dart';
import 'package:tournee_calendriers/domain/street/street.dart';
import 'package:tournee_calendriers/domain/street/street_id.dart';
import 'package:tournee_calendriers/domain/street/street_part.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_centre_streets.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_document_mapper.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_move_mapper.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/street_parts_document_mapper.dart';

import '../../application/use_cases/street_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/results.dart';
import '../../support/street_fixtures.dart';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

final _year = valueOf(CampaignYear.create(2026));

SectorOverview _overview(String id, int number) => SectorOverview(
  id: SectorId(id),
  number: valueOf(SectorNumber.create(number)),
  centre: csVillefranche,
  campaign: _year,
  activeMembers: 2,
  pendingRequests: 0,
  callerIsActive: false,
);

final _s49 = _overview('t49', 49);
final _s50 = _overview('t50', 50);

const _streets49 = 'sectors/t49/campaigns/2026/streets';
const _streets50 = 'sectors/t50/campaigns/2026/streets';
const _index = 'streetParts/69264_0420';
final _lilas = BanStreetId('69264_0420');

/// Rue des Lilas holding [count] numbers to do, from 1, odd ones.
Street _withNumbers(int count, {StreetPart held = StreetPart.whole}) => valueOf(
  Street.create(
    id: lilasId,
    name: 'Rue des Lilas',
    commune: villefranche,
    banId: BanStreetId('69264_0420'),
    part: held,
    houses: [
      for (var i = 0; i < count; i++)
        House(number: HouseNumber.plain(2 * i + 1)),
    ],
  ),
);

/// [street] as stored: what tells two streets apart (a `Street` has no
/// `==`).
Map<String, Object?>? _documentOf(Street? street) =>
    street == null ? null : streetToDocument(street);

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreCentreStreets streets;

  setUp(() {
    db = FakeFirebaseFirestore();
    streets = FirestoreCentreStreets(db);
  });

  Future<Map<String, dynamic>?> stored(String path) async =>
      (await db.doc(path).get()).data();

  /// Lets the writes sent in the background (the index) land.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  const answers = [
    ('unavailable', CentreStreetsFailure.noNetwork),
    ('deadline-exceeded', CentreStreetsFailure.noNetwork),
    ('permission-denied', CentreStreetsFailure.notAllowed),
  ];

  group('find', () {
    test('should read the street of the secteur\'s current campaign', () async {
      await db.doc('$_streets49/rue-des-lilas').set(streetToDocument(lilas));

      expect(
        _documentOf(valueOf(await streets.find(_s49, lilasId))),
        _documentOf(lilas),
      );
    });

    test('should give none when there is no such street', () async {
      expect(valueOf(await streets.find(_s49, lilasId)), isNull);
    });

    test('should give none for a street that cannot be read', () async {
      await db.doc('$_streets49/rue-des-lilas').set({'name': 'Rue des Lilas'});

      expect(valueOf(await streets.find(_s49, lilasId)), isNull);
    });

    for (final (code, failure) in answers) {
      test('should fail with ${failure.name} on $code', () async {
        whenCalling(Invocation.method(#get, null))
            .on(db.doc('$_streets49/rue-des-lilas'))
            .thenThrow(_error(code));

        expect(failureOf(await streets.find(_s49, lilasId)), failure);
      });
    }

    test('should throw any other failure', () async {
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('$_streets49/rue-des-lilas'))
          .thenThrow(_error('internal'));

      expect(streets.find(_s49, lilasId), throwsA(isA<FirebaseException>()));
    });
  });

  group('findByBanId', () {
    test('should find the street of that BAN street', () async {
      await db.doc('$_streets49/other').set({
        ...streetToDocument(_withNumbers(1)),
        'banId': '69264_0001',
      });
      await db.doc('$_streets49/rue-des-lilas').set(streetToDocument(lilas));

      expect(
        _documentOf(
          valueOf(await streets.findByBanId(_s49, BanStreetId('69264_0420'))),
        ),
        _documentOf(lilas),
      );
    });

    test(
      'should skip an unreadable street and give none without one',
      () async {
        await db.doc('$_streets49/broken').set({'banId': '69264_0420'});

        expect(
          valueOf(await streets.findByBanId(_s49, BanStreetId('69264_0420'))),
          isNull,
        );
      },
    );
  });

  group('add', () {
    test('should write the street whole, a few houses per write, and its '
        'entry in the index', () async {
      final street = _withNumbers(7);

      valueOf(await streets.add(_s50, street));
      await settle();

      final document = (await stored('$_streets50/rue-des-lilas'))!;
      expect(
        _documentOf(streetFromDocument('rue-des-lilas', document)),
        _documentOf(street),
      );
      expect((await stored(_index))!['parts'], {
        't50': {
          'number': 50,
          'centreName': 'CS Villefranche',
          'odd': 'all',
          'even': 'all',
        },
      });
    });

    test('should store the part of a street held in part', () async {
      final street = _withNumbers(
        3,
        held: part(odd: range(1, 5), even: SidePart.none),
      );

      valueOf(await streets.add(_s50, street));

      expect(
        _documentOf(
          streetFromDocument(
            'rue-des-lilas',
            (await stored('$_streets50/rue-des-lilas'))!,
          ),
        ),
        _documentOf(street),
      );
    });

    test('should write no index entry for a street typed by hand', () async {
      final manual = Street.manual(
        id: lilasId,
        name: streetName('Rue des Lilas'),
        commune: villefranche,
        numbers: [n('1')],
      );

      valueOf(await streets.add(_s50, manual));
      await settle();

      expect(await stored(_index), isNull);
    });

    for (final (code, failure) in answers) {
      test('should fail with ${failure.name} on $code', () async {
        whenCalling(Invocation.method(#set, null))
            .on(db.doc('$_streets50/rue-des-lilas'))
            .thenThrow(_error(code));

        expect(failureOf(await streets.add(_s50, lilas)), failure);
      });
    }
  });

  group('save', () {
    setUp(() async {
      await db.doc('$_streets49/rue-des-lilas').set(streetToDocument(lilas));
    });

    test(
      'should write each change and release the index once deleted',
      () async {
        final (deleted, change) = lilas.delete(by: samId, at: twoPm);

        valueOf(await streets.save(_s49, deleted, [change]));
        await settle();

        final document = (await stored('$_streets49/rue-des-lilas'))!;
        expect(document['deletedBy'], 'uid-sam');
        expect(streetFromDocument('rue-des-lilas', document).isDeleted, isTrue);
        expect((await stored(_index))!['parts'], isEmpty);
      },
    );

    test('should write the changes in order and hold the part after the '
        'last that tells', () async {
      final (deleted, deletion) = lilas.delete(by: samId, at: twoPm);
      final (restored, restore) = deleted.restore();
      final held = part(odd: range(5, 7), even: SidePart.all);
      final (narrowed, change) = valueOf(
        restored.changePart(held, by: samId, at: twoPm),
      );

      valueOf(await streets.save(_s49, narrowed, [deletion, restore, change]));
      await settle();

      expect(
        _documentOf(
          streetFromDocument(
            'rue-des-lilas',
            (await stored('$_streets49/rue-des-lilas'))!,
          ),
        ),
        _documentOf(narrowed),
      );
      expect((await stored(_index))!['parts'], {
        't49': {
          'number': 49,
          'centreName': 'CS Villefranche',
          'odd': [5, 7],
          'even': 'all',
        },
      });
    });

    test('should leave the index alone for a change that does not '
        'tell', () async {
      final (renamed, change) = lilas.renameStreet(
        streetName('Rue des Lilas Blancs'),
      );

      valueOf(await streets.save(_s49, renamed, [change]));
      await settle();

      expect(await stored(_index), isNull);
    });

    test('should fail without network', () async {
      whenCalling(Invocation.method(#update, null))
          .on(db.doc('$_streets49/rue-des-lilas'))
          .thenThrow(_error('unavailable'));
      final (deleted, change) = lilas.delete(by: samId, at: twoPm);

      expect(
        failureOf(await streets.save(_s49, deleted, [change])),
        CentreStreetsFailure.noNetwork,
      );
    });
  });

  group('move', () {
    setUp(() async {
      await db.doc('$_streets49/rue-des-lilas').set(streetToDocument(lilas));
    });

    test('should write the street whole in the other secteur, naming its '
        'source, delete it from its own, and move its index entry', () async {
      await db.doc(_index).set({
        'sector': 't49',
        'parts': {
          't49': {
            'number': 49,
            'centreName': 'CS Villefranche',
            'odd': 'all',
            'even': 'all',
          },
        },
      });

      valueOf(await streets.move(lilas, from: _s49, source: lilasId, to: _s50));
      await settle();

      expect(await stored('$_streets49/rue-des-lilas'), isNull);
      final document = (await stored('$_streets50/rue-des-lilas'))!;
      expect(document['movedFrom'], {
        'sector': 't49',
        'street': 'rue-des-lilas',
      });
      expect(
        _documentOf(streetFromDocument('rue-des-lilas', document)),
        _documentOf(lilas),
      );
      expect((await stored(_index))!['parts'], {
        't50': {
          'number': 50,
          'centreName': 'CS Villefranche',
          'odd': 'all',
          'even': 'all',
        },
      });
    });

    test(
      'should replace the street the other secteur held, when joined',
      () async {
        await db.doc('$_streets50/nationale').set({'name': 'Rue Nationale'});
        final joined = valueOf(
          Street.create(
            id: StreetId('nationale'),
            name: 'Rue des Lilas',
            commune: villefranche,
            banId: BanStreetId('69264_0420'),
            houses: lilas.houses,
          ),
        );

        valueOf(
          await streets.move(joined, from: _s49, source: lilasId, to: _s50),
        );

        final document = (await stored('$_streets50/nationale'))!;
        expect(
          _documentOf(streetFromDocument('nationale', document)),
          _documentOf(joined),
        );
        expect(document['movedFrom'], {
          'sector': 't49',
          'street': 'rue-des-lilas',
        });
        expect(await stored('$_streets49/rue-des-lilas'), isNull);
      },
    );

    test('should touch no index for a street typed by hand', () async {
      final manual = Street.manual(
        id: lilasId,
        name: streetName('Rue des Lilas'),
        commune: villefranche,
        numbers: [n('1')],
      );

      valueOf(
        await streets.move(manual, from: _s49, source: lilasId, to: _s50),
      );
      await settle();

      expect(await stored(_index), isNull);
    });
  });

  test('should name the source of a moved street in its document', () {
    expect(
      movedStreetDocument(
        lilas,
        from: SectorId('t49'),
        source: StreetId('rue-des-lilas'),
      ),
      {
        ...streetToDocument(lilas),
        'movedFrom': {'sector': 't49', 'street': 'rue-des-lilas'},
      },
    );
  });

  group('partsOf', () {
    // The index as two secteurs of the CS wrote it, the 49 last.
    Future<void> heldBy49And50() async {
      await db.doc(_index).set({
        ...heldPartWrite(
          SectorId('t50'),
          number: _s50.number,
          centre: csVillefranche,
          part: part(odd: range(19, 41), even: SidePart.none),
        ),
      });
      await db
          .doc(_index)
          .set(
            heldPartWrite(
              SectorId('t49'),
              number: _s49.number,
              centre: csVillefranche,
              part: StreetPart.whole,
            ),
            SetOptions(merge: true),
          );
    }

    test('should give the parts of the secteurs besides the one asked '
        'for (#195)', () async {
      await heldBy49And50();

      expect(await streets.partsOf(_lilas, besides: _s49.id), [
        SectorPart(
          sector: _s50.number,
          centre: csVillefranche,
          part: part(odd: range(19, 41), even: SidePart.none),
        ),
      ]);
      expect(
        (await streets.partsOf(
          _lilas,
          besides: _s50.id,
        )).map((each) => each.sector.value),
        [49],
      );
    });

    test('should give every secteur\'s part when none is left out', () async {
      await heldBy49And50();

      expect(
        (await streets.partsOf(_lilas)).map((each) => each.sector.value),
        unorderedEquals([49, 50]),
      );
    });

    test('should give none for a street no secteur holds', () async {
      expect(await streets.partsOf(_lilas, besides: _s49.id), isEmpty);
    });

    test('should give none when the index cannot be read', () async {
      await heldBy49And50();
      whenCalling(Invocation.method(#get, null))
          .on(db.doc(_index))
          .thenThrow(_error('permission-denied'));

      expect(await streets.partsOf(_lilas, besides: _s49.id), isEmpty);
    });
  });
}
