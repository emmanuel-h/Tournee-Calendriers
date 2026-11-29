// The secteurs in Firestore, against an in-memory Firestore
// (fake_cloud_firestore, PLAN §11).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:tournee_calendriers/domain/sector/join_code.dart';
import 'package:tournee_calendriers/domain/sector/sector.dart';
import 'package:tournee_calendriers/domain/sector/sector_change.dart';
import 'package:tournee_calendriers/domain/sector/sector_id.dart';
import 'package:tournee_calendriers/domain/sector/sector_loss.dart';
import 'package:tournee_calendriers/domain/sector/sector_repository.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_sector_directory.dart';
import 'package:tournee_calendriers/infrastructure/firestore/firestore_sector_repository.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/sector_document_mapper.dart';

import '../../domain/sector/my_sectors_fixtures.dart';
import '../../domain/sector/sector_fixtures.dart';
import '../../support/results.dart';
import '../../support/scripted_random.dart';

/// Secteur 49 of the CS Villefranche, just created by Manu.
final created = Sector.createdBy(
  id: sectorId,
  number: number49,
  centre: csVillefranche,
  campaign: campaign2026,
  joinCode: firstCode,
  creator: manuId,
  creatorName: nameOf('Manu'),
  at: createdAt,
  communes: [villefrancheCommune],
);

/// The indexes of `2`, `3`, `4`, `5`, `6`, `7` in the code alphabet: the
/// code `234567` once drawn.
final draws234567 = [
  for (final character in '234567'.split(''))
    JoinCode.alphabet.indexOf(character),
];

FirebaseException firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

/// An in-memory Firestore where a teammate writes while a secteur is
/// being deleted: [beforeCommit] and [afterCommit] run around the commit
/// of each write batch, given its number (the first is 0).
final class TeammateWriting extends FakeFirebaseFirestore {
  /// How many batches were committed.
  var commits = 0;

  Future<void> Function(int batch)? beforeCommit;
  Future<void> Function(int batch)? afterCommit;

  @override
  WriteBatch batch() => _WatchedBatch(super.batch(), this);
}

final class _WatchedBatch implements WriteBatch {
  _WatchedBatch(this._batch, this._db);

  final WriteBatch _batch;
  final TeammateWriting _db;

  @override
  void delete(DocumentReference document) => _batch.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _batch.set(document, data, options);

  @override
  void update<T>(DocumentReference<T> document, T data) =>
      _batch.update(document, data);

  @override
  Future<void> commit() async {
    final batch = _db.commits;
    await _db.beforeCommit?.call(batch);
    await _batch.commit();
    _db.commits++;
    await _db.afterCommit?.call(batch);
  }
}

void main() {
  late FakeFirebaseFirestore db;

  FirestoreSectorRepository repository([Iterable<int> draws = const []]) =>
      FirestoreSectorRepository(db, random: ScriptedRandom(draws));

  Future<Map<String, dynamic>?> stored(String path) async =>
      (await db.doc(path).get()).data();

  setUp(() => db = FakeFirebaseFirestore());

  group('add', () {
    test('should store the secteur with all that makes it findable', () async {
      final result = await repository().add(created);

      expect(valueOf(result), same(created));
      expect(await stored('sectors/t49'), sectorToDocument(created));
      expect(
        await stored('sectors/t49/members/uid-manu'),
        memberToDocument(manu),
      );
      expect(
        await stored('sectors/t49/campaigns/2026'),
        firstCampaignDocument(created),
      );
      expect(await stored('joinCodes/K7P2QX'), joinCodeDocument(created));
      expect(await stored('sectorKeys/villefranche_49'), {'sectorId': 't49'});
      expect(await stored('rescueCentres/villefranche'), {
        'name': 'CS Villefranche',
      });
      expect(await stored('sectors/t49/names/manu'), {'member': 'uid-manu'});
    });

    test('should store its first campaign ended by the creator when told '
        'its CS\'s year is', () async {
      valueOf(await repository().add(created, campaignEnded: true));

      final campaign = (await stored('sectors/t49/campaigns/2026'))!;
      expect(campaign['endedBy'], 'uid-manu');
      expect(campaign['endedAt'], isA<Timestamp>());
      expect(campaign['previousYear'], isNull);
    });

    test('should refuse a number already taken in the same station', () async {
      // Written « CIS Villefranche » by someone else: the same station.
      await db.doc('sectorKeys/villefranche_49').set({'sectorId': 'other'});

      final result = await repository().add(created);

      expect(failureOf(result), AddSectorFailure.alreadyExists);
      expect(await stored('sectors/t49'), isNull);
      expect(await stored('joinCodes/K7P2QX'), isNull);
    });

    test('should accept the same number in another station', () async {
      await db.doc('sectorKeys/villefranche-sur-saone_49').set({
        'sectorId': 'other',
      });

      expect(
        await repository().add(created),
        isA<Ok<Sector, AddSectorFailure>>(),
      );
    });

    test('should draw another code when the code is taken', () async {
      await db.doc('joinCodes/K7P2QX').set({'sectorId': 'other'});

      final stored0 = valueOf(await repository(draws234567).add(created));

      expect(stored0.joinCode, codeOf('234567'));
      expect(stored0.members, created.members);
      expect((await stored('sectors/t49'))!['joinCode'], '234567');
      expect(await stored('joinCodes/234567'), joinCodeDocument(created));
      expect(await stored('joinCodes/K7P2QX'), {'sectorId': 'other'});
    });

    test('should give up after drawing taken codes again and again', () async {
      await db.doc('joinCodes/K7P2QX').set({'sectorId': 'other'});
      await db.doc('joinCodes/222222').set({'sectorId': 'other'});
      final twos = List.filled(
        JoinCode.length * FirestoreSectorRepository.maxCodeDraws,
        JoinCode.alphabet.indexOf('2'),
      );

      await expectLater(repository(twos).add(created), throwsStateError);
      expect(await stored('sectors/t49'), isNull);
    });

    test('should keep the name of a station already known', () async {
      await db.doc('rescueCentres/villefranche').set({
        'name': 'CIS Villefranche',
      });

      await repository().add(created);

      expect(await stored('rescueCentres/villefranche'), {
        'name': 'CIS Villefranche',
      });
    });

    test('should tell when the server cannot be reached', () async {
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectorKeys/villefranche_49'))
          .thenThrow(firestoreError('unavailable'));

      final result = await repository().add(created);

      expect(failureOf(result), AddSectorFailure.noNetwork);
    });

    test('should tell when the server does not answer in time', () async {
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectorKeys/villefranche_49'))
          .thenThrow(firestoreError('deadline-exceeded'));

      final result = await repository().add(created);

      expect(failureOf(result), AddSectorFailure.noNetwork);
    });

    test('should tell when the server says the creator is not an '
        'admin', () async {
      // What the security rules answer once `admins/{uid}` is gone.
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectorKeys/villefranche_49'))
          .thenThrow(firestoreError('permission-denied'));

      final result = await repository().add(created);

      expect(failureOf(result), AddSectorFailure.notAdmin);
    });

    test('should throw any other failure of the server', () async {
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectorKeys/villefranche_49'))
          .thenThrow(firestoreError('internal'));

      await expectLater(
        repository().add(created),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  group('find and watch', () {
    Future<void> storeTeam() async {
      await repository().add(created);
      for (final member in [lea, julie]) {
        await db
            .doc('sectors/t49/members/${member.id.value}')
            .set(memberToDocument(member));
      }
    }

    test('should find the secteur with every member', () async {
      await storeTeam();

      final found = (await repository().find(sectorId))!;

      expect(found.number, number49);
      expect(found.joinCode, firstCode);
      expect(found.members, [manu, lea, julie]);
    });

    test('should find nothing when there is no such secteur', () async {
      expect(await repository().find(SectorId('nope')), isNull);
    });

    test('should follow requests and acceptances live', () async {
      await repository().add(created);
      // The in-memory Firestore applies a transaction's writes a moment
      // after it completes.
      await pumpEventQueue();
      final seen = <List<String>>[];
      final subscription = repository()
          .watch(sectorId)
          .listen(
            (sector) => seen.add([
              for (final member in sector!.members)
                '${member.id.value}:${member.status.name}',
            ]),
          );
      await pumpEventQueue();

      await db
          .doc('sectors/t49/members/uid-julie')
          .set(joinRequestDocument(julieRequest));
      await pumpEventQueue();
      final (accepted, change) = valueOf(
        team(members: [manu, julie])
            .accept(julieId, by: manuAsAdmin, at: leaAcceptedAt),
      );
      await repository().save(accepted, change);
      await pumpEventQueue();
      await subscription.cancel();

      expect(seen, [
        ['uid-manu:active'],
        ['uid-manu:active', 'uid-julie:pending'],
        ['uid-manu:active', 'uid-julie:active'],
      ]);
    });

    test('should give null once the secteur is deleted', () async {
      await storeTeam();
      final seen = <Sector?>[];
      final subscription = repository().watch(sectorId).listen(seen.add);
      await pumpEventQueue();

      await repository().delete(valueOf(team().delete(by: manuAsAdmin)));
      await pumpEventQueue();
      await subscription.cancel();

      expect(seen.first, isNotNull);
      expect(seen.last, isNull);
    });

    test('should pass on a secteur it cannot read', () async {
      await db.doc('sectors/t49').set({'number': 49});
      await db.doc('sectors/t49/members/uid-manu').set(memberToDocument(manu));

      await expectLater(repository().find(sectorId), throwsFormatException);
    });
  });

  group('save', () {
    test('should add the commune to the stored list only', () async {
      await repository().add(created);
      final (added, change) = valueOf(
        team(communes: [villefrancheCommune])
            .addCommune(gleizeCommune, by: leaActing),
      );

      final saved = await repository().save(added, change);
      await pumpEventQueue();

      expect(valueOf(saved), same(added));
      expect((await stored('sectors/t49'))!['communes'], [
        {
          'code': '69264',
          'name': 'Villefranche-sur-Saône',
          'lat': 45.9837,
          'lon': 4.726,
        },
        {'code': '69092', 'name': 'Gleizé', 'lat': 45.9915, 'lon': 4.6883},
      ]);
      expect(await repository().find(sectorId), isA<Sector>());
    });

    test('should take the commune out of the stored list only', () async {
      await repository().add(created);
      await db.doc('sectors/t49').update({
        'communes': FieldValue.arrayUnion([communeEntry(gleizeCommune)]),
      });
      final (removed, change) = valueOf(
        team(communes: [villefrancheCommune, gleizeCommune])
            .removeCommune(villefrancheCommune.inseeCode, by: leaActing),
      );

      final saved = await repository().save(removed, change);
      await pumpEventQueue();

      expect(valueOf(saved), same(removed));
      expect((await stored('sectors/t49'))!['communes'], [
        communeEntry(gleizeCommune),
      ]);
    });

    test('should write the acceptance on the member only', () async {
      await repository().add(created);
      await db
          .doc('sectors/t49/members/uid-julie')
          .set(joinRequestDocument(julieRequest));
      final (accepted, change) = valueOf(
        team(members: [manu, julie])
            .accept(julieId, by: manuAsAdmin, at: leaAcceptedAt),
      );

      final saved = await repository().save(accepted, change);
      await pumpEventQueue();

      expect(valueOf(saved), same(accepted));
      expect(await stored('sectors/t49/members/uid-julie'), {
        ...joinRequestDocument(julieRequest),
        'status': 'active',
        'acceptedBy': 'uid-manu',
        'acceptedAt': Timestamp.fromDate(leaAcceptedAt),
      });
    });

    test('should write only the new name on the member renamed', () async {
      await repository().add(created);
      await db.doc('sectors/t49/members/uid-lea').set(memberToDocument(lea));
      final (renamed, change) = valueOf(
        team().rename(nameOf('Léa B.'), by: leaId),
      );

      final saved = await repository().save(renamed, change);
      await pumpEventQueue();

      expect(valueOf(saved), same(renamed));
      expect(await stored('sectors/t49/members/uid-lea'), {
        ...memberToDocument(lea),
        'displayName': 'Léa B.',
      });
      expect(
        await stored('sectors/t49/members/uid-manu'),
        memberToDocument(manu),
      );
    });

    group('a member renamed holding the new name', () {
      late Sector renamed;
      late SectorChange change;

      setUp(() async {
        await repository().add(created);
        await db.doc('sectors/t49/members/uid-lea').set(memberToDocument(lea));
        await db.doc('sectors/t49/names/lea').set({'member': 'uid-lea'});
        (renamed, change) = valueOf(team().rename(nameOf('Léa B.'), by: leaId));
      });

      test('should hold the new name and free the old one', () async {
        valueOf(await repository().save(renamed, change));

        expect(await stored('sectors/t49/names/lea b'), {'member': 'uid-lea'});
        expect(await stored('sectors/t49/names/lea'), isNull);
        expect(await stored('sectors/t49/names/manu'), {'member': 'uid-manu'});
      });

      test('should keep an old name another member holds', () async {
        // A team of before #148: Léa's name was never held for her.
        await db.doc('sectors/t49/names/lea').set({'member': 'uid-julie'});

        valueOf(await repository().save(renamed, change));

        expect(await stored('sectors/t49/names/lea'), {'member': 'uid-julie'});
        expect(await stored('sectors/t49/names/lea b'), {'member': 'uid-lea'});
      });

      test('should keep the name held when only its case or accents '
          'change', () async {
        final (again, sameName) = valueOf(
          team().rename(nameOf('LEA'), by: leaId),
        );

        valueOf(await repository().save(again, sameName));

        expect(await stored('sectors/t49/names/lea'), {'member': 'uid-lea'});
        expect(
          (await stored('sectors/t49/members/uid-lea'))!['displayName'],
          'LEA',
        );
      });

      test(
        'should keep the new name when it is already the member\'s',
        () async {
          await db.doc('sectors/t49/names/lea b').set({'member': 'uid-lea'});

          valueOf(await repository().save(renamed, change));

          expect(await stored('sectors/t49/names/lea b'), {
            'member': 'uid-lea',
          });
          expect(
            (await stored('sectors/t49/members/uid-lea'))!['displayName'],
            'Léa B.',
          );
        },
      );

      test('should change nothing when another member holds the new '
          'name', () async {
        await db.doc('sectors/t49/names/lea b').set({'member': 'uid-julie'});

        final saved = await repository().save(renamed, change);

        expect(failureOf(saved), SectorWriteFailure.nameTaken);
        expect(
          await stored('sectors/t49/members/uid-lea'),
          memberToDocument(lea),
        );
        expect(await stored('sectors/t49/names/lea'), {'member': 'uid-lea'});
      });

      test('should write nothing when the member is gone', () async {
        await db.doc('sectors/t49/members/uid-lea').delete();

        expect(
          valueOf(await repository().save(renamed, change)),
          same(renamed),
        );
        expect(await stored('sectors/t49/members/uid-lea'), isNull);
        expect(await stored('sectors/t49/names/lea b'), isNull);
      });

      for (final (code, failure) in [
        ('unavailable', SectorWriteFailure.noNetwork),
        ('permission-denied', SectorWriteFailure.nameTaken),
      ]) {
        test('should change nothing when the server answers $code', () async {
          whenCalling(Invocation.method(#get, null))
              .on(db.doc('sectors/t49/names/lea b'))
              .thenThrow(firestoreError(code));

          final saved = await repository().save(renamed, change);

          expect(failureOf(saved), failure);
          expect(
            await stored('sectors/t49/members/uid-lea'),
            memberToDocument(lea),
          );
        });
      }

      test('should throw any other failure of the server', () async {
        whenCalling(Invocation.method(#get, null))
            .on(db.doc('sectors/t49/names/lea b'))
            .thenThrow(firestoreError('internal'));

        await expectLater(
          repository().save(renamed, change),
          throwsA(isA<FirebaseException>()),
        );
      });
    });

    for (final (name, act)
        in <
          (
            String,
            Result<(Sector, SectorChange), SectorCommandFailure> Function(
              Sector,
            ),
          )
        >[
          ('refused', (t) => t.refuse(julieId, by: leaActing)),
          ('removed', (t) => t.remove(leaId, by: manuAsAdmin)),
          ('leaving', (t) => t.leave(by: leaId)),
          ('cancelling', (t) => t.leave(by: julieId)),
        ]) {
      test('should delete the member document of a member $name, and the '
          'name they held', () async {
        await repository().add(created);
        for (final member in [lea, julie]) {
          await db
              .doc('sectors/t49/members/${member.id.value}')
              .set(memberToDocument(member));
          await db
              .doc('sectors/t49/names/${member.name.key}')
              .set(nameEntryDocument(member.id));
        }
        final (after, change) = valueOf(act(team()));
        final gone = (change as MemberChange).member;

        final saved = await repository().save(after, change);
        await pumpEventQueue();

        expect(valueOf(saved), same(after));
        expect(await stored('sectors/t49/members/${gone.id.value}'), isNull);
        expect(await stored('sectors/t49/names/${gone.name.key}'), isNull);
        expect(await stored('sectors/t49/members/uid-manu'), isNotNull);
        expect(await stored('sectors/t49/names/manu'), isNotNull);
      });
    }

    test('should replace the join code everywhere it is stored', () async {
      await repository().add(created);
      final (renewed, change) = valueOf(
        team().regenerateCode(
          by: manuAsAdmin,
          random: ScriptedRandom(draws234567),
        ),
      );

      final saved = await repository().save(renewed, change);

      expect(valueOf(saved), same(renewed));
      expect((await stored('sectors/t49'))!['joinCode'], '234567');
      expect(await stored('joinCodes/K7P2QX'), isNull);
      expect(await stored('joinCodes/234567'), joinCodeDocument(created));
    });

    test('should draw another code when the new code is taken', () async {
      await repository().add(created);
      await db.doc('joinCodes/234567').set({'sectorId': 'other'});
      final (renewed, change) = valueOf(
        team().regenerateCode(
          by: manuAsAdmin,
          random: ScriptedRandom(draws234567),
        ),
      );
      // The adapter draws `K7P2QX` first, the old code: drawn again.
      final draws = [
        for (final character in 'K7P2QX'.split(''))
          JoinCode.alphabet.indexOf(character),
        for (final character in '765432'.split(''))
          JoinCode.alphabet.indexOf(character),
      ];

      final saved = valueOf(await repository(draws).save(renewed, change));

      // The secteur as stored, with the code the server took.
      expect(saved.joinCode, codeOf('765432'));
      expect(saved.id, sectorId);
      expect(saved.members, renewed.members);
      expect((await stored('sectors/t49'))!['joinCode'], '765432');
      expect(await stored('joinCodes/765432'), joinCodeDocument(created));
      expect(await stored('joinCodes/234567'), {'sectorId': 'other'});
      expect(await stored('joinCodes/K7P2QX'), isNull);
    });
  });

  group('an admin joining', () {
    // Sam, an admin outside the team, joins the 49 (PLAN §5.12).
    final joinedAt = DateTime.utc(2026, 11, 2, 10);

    (Sector, SectorChange) samJoins() => valueOf(
      team().joinAsAdmin(by: samAsAdmin, name: nameOf('Sam'), at: joinedAt),
    );

    test('should write their own member document, already active', () async {
      await repository().add(created);
      final (joined, change) = samJoins();

      final saved = await repository().save(joined, change);
      await pumpEventQueue();

      expect(valueOf(saved), same(joined));
      expect(await stored('sectors/t49/members/uid-sam'), {
        'displayName': 'Sam',
        'status': 'active',
        'requestedAt': Timestamp.fromDate(joinedAt),
        'acceptedBy': 'uid-sam',
        'acceptedAt': Timestamp.fromDate(joinedAt),
      });
      expect(await stored('sectors/t49/names/sam'), {'member': 'uid-sam'});
    });

    test('should write nothing when a member holds the name', () async {
      await repository().add(created);
      await db.doc('sectors/t49/names/sam').set({'member': 'uid-lea'});
      final (joined, change) = samJoins();

      final saved = await repository().save(joined, change);

      expect(failureOf(saved), SectorWriteFailure.nameTaken);
      expect(await stored('sectors/t49/members/uid-sam'), isNull);
    });

    test('should tell and write nothing when the server cannot be '
        'reached', () async {
      await repository().add(created);
      final (joined, change) = samJoins();
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectors/t49/names/sam'))
          .thenThrow(firestoreError('unavailable'));

      final saved = await repository().save(joined, change);
      await pumpEventQueue();

      expect(failureOf(saved), SectorWriteFailure.noNetwork);
      expect(await stored('sectors/t49/members/uid-sam'), isNull);
    });

    test('should tell and write nothing when the server says the phone is '
        'not an admin\'s', () async {
      await repository().add(created);
      final (joined, change) = samJoins();
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectors/t49/names/sam'))
          .thenThrow(firestoreError('permission-denied'));

      final saved = await repository().save(joined, change);
      await pumpEventQueue();

      expect(failureOf(saved), SectorWriteFailure.notAdmin);
      expect(await stored('sectors/t49/members/uid-sam'), isNull);
    });

    test('should throw any other failure of the server', () async {
      await repository().add(created);
      final (joined, change) = samJoins();
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectors/t49/names/sam'))
          .thenThrow(firestoreError('internal'));

      await expectLater(
        repository().save(joined, change),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  test('should tell when a new code is asked offline', () async {
    await repository().add(created);
    final (renewed, change) = valueOf(
      team().regenerateCode(
        by: manuAsAdmin,
        random: ScriptedRandom(draws234567),
      ),
    );
    whenCalling(Invocation.method(#get, null))
        .on(db.doc('joinCodes/234567'))
        .thenThrow(firestoreError('unavailable'));

    final saved = await repository().save(renewed, change);

    expect(failureOf(saved), SectorWriteFailure.noNetwork);
    expect((await stored('sectors/t49'))!['joinCode'], 'K7P2QX');
  });

  test('should tell when the server says a new code is not the phone\'s '
      'to ask', () async {
    await repository().add(created);
    final (renewed, change) = valueOf(
      team().regenerateCode(
        by: manuAsAdmin,
        random: ScriptedRandom(draws234567),
      ),
    );
    whenCalling(Invocation.method(#get, null))
        .on(db.doc('joinCodes/234567'))
        .thenThrow(firestoreError('permission-denied'));

    final saved = await repository().save(renewed, change);

    expect(failureOf(saved), SectorWriteFailure.notAdmin);
    expect((await stored('sectors/t49'))!['joinCode'], 'K7P2QX');
  });

  test('should throw any other failure of a new code', () async {
    await repository().add(created);
    final (renewed, change) = valueOf(
      team().regenerateCode(
        by: manuAsAdmin,
        random: ScriptedRandom(draws234567),
      ),
    );
    whenCalling(Invocation.method(#get, null))
        .on(db.doc('joinCodes/234567'))
        .thenThrow(firestoreError('internal'));

    await expectLater(
      repository().save(renewed, change),
      throwsA(isA<FirebaseException>()),
    );
  });

  group('delete', () {
    test('should delete the secteur and all it holds, nothing else', () async {
      await repository().add(created);
      await db.doc('sectors/t49/members/uid-lea').set(memberToDocument(lea));
      await db.doc('sectors/t49/campaigns/2026/streets/lilas').set({
        'name': 'Rue des Lilas',
      });
      await db.doc('sectors/t49/campaigns/2026/rounds/round-1').set({
        'housesVisited': 23,
      });
      await db.doc('sectors/t50/campaigns/2026/streets/roses').set({
        'name': 'Allée des Roses',
      });
      await db.doc('sectors/t50/campaigns/2026/rounds/round-2').set({
        'housesVisited': 12,
      });

      final deletion = valueOf(team().delete(by: manuAsAdmin));

      final deleted = await repository().delete(deletion);

      expect(valueOf(deleted), same(deletion));
      for (final path in [
        'sectors/t49',
        'sectors/t49/members/uid-manu',
        'sectors/t49/members/uid-lea',
        'sectors/t49/campaigns/2026',
        'sectors/t49/campaigns/2026/streets/lilas',
        'sectors/t49/campaigns/2026/rounds/round-1',
        'sectors/t49/names/manu',
        'joinCodes/K7P2QX',
        'sectorKeys/villefranche_49',
      ]) {
        expect(await stored(path), isNull, reason: path);
      }
      expect(
        await stored('sectors/t50/campaigns/2026/streets/roses'),
        isNotNull,
      );
      expect(
        await stored('sectors/t50/campaigns/2026/rounds/round-2'),
        isNotNull,
      );
      expect(await stored('rescueCentres/villefranche'), isNotNull);
    });

    test('should remove the secteur\'s entry from the index of each of its '
        'streets from the BAN, keeping the other secteurs\' entries', () async {
      await repository().add(created);
      await db.doc('sectors/t49/campaigns/2026/streets/lilas').set({
        'name': 'Rue des Lilas',
        'banId': '69264_0420',
      });
      await db.doc('sectors/t49/campaigns/2026/streets/chemin').set({
        'name': 'Chemin à la main',
        'banId': null,
      });
      Map<String, Object> entry(int number) => {
        'number': number,
        'centreName': 'CS Villefranche',
        'odd': 'all',
        'even': 'all',
      };
      await db.doc('streetParts/69264_0420').set({
        'sector': 't12',
        'parts': {'t49': entry(49), 't12': entry(12)},
      });

      await repository().delete(valueOf(team().delete(by: manuAsAdmin)));
      await pumpEventQueue();

      expect(await stored('streetParts/69264_0420'), {
        'sector': 't49',
        'parts': {'t12': entry(12)},
      });
      expect(
        (await db.collection('streetParts').get()).docs.map((doc) => doc.id),
        ['69264_0420'],
      );
    });

    test('should delete the other members only with the secteur, so they '
        'learn it was deleted, not that they were removed', () async {
      await repository().add(created);
      await db.doc('sectors/t49/members/uid-lea').set(memberToDocument(lea));
      await db.doc('sectors/t49/campaigns/2026/streets/lilas').set({
        'name': 'Rue des Lilas',
      });
      final seen = <SectorLoss>[];
      final leasPhone = FirestoreSectorDirectory(db)
          .watchMembership(sector49, leaId)
          .listen(seen.add);
      await pumpEventQueue();

      await repository().delete(valueOf(team().delete(by: manuAsAdmin)));
      await pumpEventQueue();
      await leasPhone.cancel();

      expect(seen, [SectorLoss.deleted]);
    });

    test('should delete a secteur its creator left, with the members '
        'left in it', () async {
      await repository().add(created);
      await db.doc('sectors/t49/members/uid-manu').delete();
      await db.doc('sectors/t49/members/uid-lea').set(memberToDocument(lea));

      final deleted = await repository().delete(
        valueOf(team(members: [lea]).delete(by: samAsAdmin)),
      );

      expect(deleted, isA<Ok<SectorDeleted, SectorWriteFailure>>());
      expect(await stored('sectors/t49'), isNull);
      expect(await stored('sectors/t49/members/uid-lea'), isNull);
      expect(await stored('sectors/t49/members/uid-manu'), isNull);
    });

    test('should delete a secteur nobody is in any more', () async {
      await repository().add(created);
      await db.doc('sectors/t49/members/uid-manu').delete();

      await repository().delete(
        valueOf(team(members: []).delete(by: samAsAdmin)),
      );

      expect(await stored('sectors/t49'), isNull);
      expect(await stored('joinCodes/K7P2QX'), isNull);
    });

    test('should delete in batches of at most 500 writes', () async {
      await repository().add(created);
      for (var i = 0; i < 520; i++) {
        await db.doc('sectors/t49/campaigns/2026/streets/s$i').set({'n': i});
      }

      await repository().delete(valueOf(team().delete(by: manuAsAdmin)));

      final left = await db
          .collection('sectors/t49/campaigns/2026/streets')
          .get();
      expect(left.docs, isEmpty);
    });

    test('should tell and delete nothing when the server cannot be '
        'reached', () async {
      await repository().add(created);
      // Only the reads asked of the server fail (`get` with options), so
      // the test can still look at what is stored.
      whenCalling(Invocation.method(#get, [isA<GetOptions>()]))
          .on(db.doc('sectors/t49'))
          .thenThrow(firestoreError('unavailable'));

      final deleted = await repository().delete(
        valueOf(team().delete(by: manuAsAdmin)),
      );

      expect(failureOf(deleted), SectorWriteFailure.noNetwork);
      expect(await stored('sectors/t49'), isNotNull);
      expect(await stored('sectors/t49/campaigns/2026'), isNotNull);
    });

    test('should tell and delete nothing when the server says the phone '
        'is not an admin\'s', () async {
      await repository().add(created);
      whenCalling(Invocation.method(#get, [isA<GetOptions>()]))
          .on(db.doc('sectors/t49'))
          .thenThrow(firestoreError('permission-denied'));

      final deleted = await repository().delete(
        valueOf(team().delete(by: manuAsAdmin)),
      );

      expect(failureOf(deleted), SectorWriteFailure.notAdmin);
      expect(await stored('sectors/t49'), isNotNull);
      expect(await stored('sectors/t49/campaigns/2026'), isNotNull);
    });

    test('should tell and delete nothing when the server refuses a member '
        'no longer an admin what only an admin deletes', () async {
      // A member may read the secteur, not delete its streets: the first
      // deletion is refused, before anything goes.
      await repository().add(created);
      whenCalling(Invocation.method(#delete, null))
          .on(db.doc('sectors/t49/campaigns/2026'))
          .thenThrow(firestoreError('permission-denied'));

      final deleted = await repository().delete(
        valueOf(team().delete(by: manuAsAdmin)),
      );

      expect(failureOf(deleted), SectorWriteFailure.notAdmin);
      expect(await stored('sectors/t49'), isNotNull);
    });

    group('while a teammate writes', () {
      late TeammateWriting teammate;

      setUp(() async {
        db = teammate = TeammateWriting();
        await repository().add(created);
        await db.doc('sectors/t49/campaigns/2026/streets/lilas').set({
          'name': 'Rue des Lilas',
        });
      });

      test('should delete a street written once the first batch went, its '
          'campaign already gone', () async {
        teammate.afterCommit = (batch) async {
          if (batch == 0) {
            await db.doc('sectors/t49/campaigns/2026/streets/roses').set({
              'name': 'Allée des Roses',
            });
          }
        };

        final deleted = await repository().delete(
          valueOf(team().delete(by: manuAsAdmin)),
        );

        expect(deleted, isA<Ok<SectorDeleted, SectorWriteFailure>>());
        expect(
          await stored('sectors/t49/campaigns/2026/streets/roses'),
          isNull,
        );
        expect(
          await stored('sectors/t49/campaigns/2026/streets/lilas'),
          isNull,
        );
        expect(await stored('sectors/t49'), isNull);
      });

      test('should delete a request to join sent as the secteur itself '
          'goes', () async {
        // Batch 0 holds the campaign and its street, batch 1 the secteur
        // with the members listed just before it.
        teammate.beforeCommit = (batch) async {
          if (batch == 1) {
            await db.doc('sectors/t49/members/uid-sam').set({
              'status': 'pending',
            });
            await db.doc('sectors/t49/names/sam').set({'member': 'uid-sam'});
          }
        };

        await repository().delete(valueOf(team().delete(by: manuAsAdmin)));

        expect(await stored('sectors/t49/members/uid-sam'), isNull);
        expect(await stored('sectors/t49/names/sam'), isNull);
        expect(await stored('sectors/t49/members/uid-manu'), isNull);
        expect(await stored('sectors/t49'), isNull);
      });

      test('should give up listing again after a few rounds when the '
          'teammate never stops, the secteur deleted', () async {
        teammate.afterCommit = (batch) async {
          await db.doc('sectors/t49/campaigns/2026/streets/s$batch').set({
            'n': batch,
          });
        };

        final deleted = await repository().delete(
          valueOf(team().delete(by: manuAsAdmin)),
        );

        expect(deleted, isA<Ok<SectorDeleted, SectorWriteFailure>>());
        expect(await stored('sectors/t49'), isNull);
        // The contents deleted [maxDeletePasses] times, then the secteur
        // once, and no member listed after it.
        expect(teammate.commits, FirestoreSectorRepository.maxDeletePasses + 1);
      });
    });

    group('releasing its entries in the index', () {
      setUp(() async {
        await repository().add(created);
        await db.doc('sectors/t49/campaigns/2026/streets/lilas').set({
          'name': 'Rue des Lilas',
          'banId': '69264_0420',
        });
      });

      for (final (code, failure) in [
        ('unavailable', SectorWriteFailure.noNetwork),
        ('permission-denied', SectorWriteFailure.notAdmin),
      ]) {
        test('should tell $failure and keep the secteur and its streets when '
            'the index answers $code', () async {
          whenCalling(Invocation.method(#set, null))
              .on(db.doc('streetParts/69264_0420'))
              .thenThrow(firestoreError(code));

          final deleted = await repository().delete(
            valueOf(team().delete(by: manuAsAdmin)),
          );

          expect(failureOf(deleted), failure);
          expect(await stored('sectors/t49'), isNotNull);
          expect(
            await stored('sectors/t49/campaigns/2026/streets/lilas'),
            isNotNull,
          );
        });
      }

      test('should throw any other failure of the index', () async {
        whenCalling(Invocation.method(#set, null))
            .on(db.doc('streetParts/69264_0420'))
            .thenThrow(firestoreError('internal'));

        await expectLater(
          repository().delete(valueOf(team().delete(by: manuAsAdmin))),
          throwsA(isA<FirebaseException>()),
        );
      });
    });

    test('should throw any other failure of the server', () async {
      await repository().add(created);
      whenCalling(Invocation.method(#get, null))
          .on(db.doc('sectors/t49'))
          .thenThrow(firestoreError('internal'));

      await expectLater(
        repository().delete(valueOf(team().delete(by: manuAsAdmin))),
        throwsA(isA<FirebaseException>()),
      );
    });
  });
}
