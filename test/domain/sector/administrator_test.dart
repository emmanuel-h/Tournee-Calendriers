import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';

import '../../support/results.dart';
import 'sector_fixtures.dart';

/// A uid as Firebase's anonymous accounts have them: 28 letters and digits.
const uid28 = 'k3Jx9vQe2LmT8pWzR1cYb6NdHa4s';

void main() {
  group('DeviceIdentifier.parse', () {
    test('should take the 28 letters and digits of an anonymous uid', () {
      expect(valueOf(DeviceIdentifier.parse(uid28)), MemberId(uid28));
    });

    test('should drop the spaces and line breaks a paste brings around it', () {
      expect(valueOf(DeviceIdentifier.parse(' \n$uid28\t ')), MemberId(uid28));
    });

    test('should take 20 characters, and refuse 19', () {
      expect(valueOf(DeviceIdentifier.parse('a' * 20)), MemberId('a' * 20));
      expect(
        failureOf(DeviceIdentifier.parse('a' * 19)),
        DeviceIdentifierFailure.malformed,
      );
    });

    test('should take 128 characters, and refuse 129', () {
      expect(valueOf(DeviceIdentifier.parse('Z9' * 64)), MemberId('Z9' * 64));
      expect(
        failureOf(DeviceIdentifier.parse('${'Z9' * 64}a')),
        DeviceIdentifierFailure.malformed,
      );
    });

    test('should refuse what holds anything but letters and digits', () {
      for (final typed in [
        'k3Jx9vQe2LmT8pWz R1cYb6NdHa4s',
        'k3Jx9vQe2LmT8pWz-R1cYb6NdHa4s',
        'k3Jx9vQe2LmT8pWz/R1cYb6NdHa4s',
        'k3Jx9vQe2LmT8pWzéR1cYb6NdHa4s',
      ]) {
        expect(
          failureOf(DeviceIdentifier.parse(typed)),
          DeviceIdentifierFailure.malformed,
          reason: typed,
        );
      }
    });

    test('should say nothing was typed for spaces alone', () {
      expect(
        failureOf(DeviceIdentifier.parse('  ')),
        DeviceIdentifierFailure.blank,
      );
      expect(
        failureOf(DeviceIdentifier.parse('')),
        DeviceIdentifierFailure.blank,
      );
    });
  });

  group('Administrator', () {
    final lea = Administrator(
      id: leaId,
      name: nameOf('Léa'),
      grants: grantsInVillefranche({Permission.teams}),
    );
    final superAdmin = Administrator(
      id: manuId,
      name: nameOf('Manu'),
      grants: AdminGrants(global: {GlobalPermission.admins}),
      holdsGlobal: true,
    );

    test('should be changed and removed by the super admin when it holds no '
        'global permission', () {
      expect(lea.mayBeChangedBy(manuId), isTrue);
      expect(lea.mayBeRemovedBy(manuId), isTrue);
    });

    test('should let the super admin change their own document, never '
        'remove it', () {
      expect(superAdmin.mayBeChangedBy(manuId), isTrue);
      expect(superAdmin.mayBeRemovedBy(manuId), isFalse);
    });

    test('should be neither changed nor removed by another when it holds a '
        'global permission', () {
      final console = Administrator(
        id: samId,
        grants: AdminGrants(global: {GlobalPermission.centres}),
        holdsGlobal: true,
      );

      expect(console.mayBeChangedBy(manuId), isFalse);
      expect(console.mayBeRemovedBy(manuId), isFalse);
    });

    test('should be protected by a `global` field even when it grants '
        'nothing the app knows', () {
      // `global: []` or an unknown name: the rules see the field.
      final console = Administrator(id: samId, holdsGlobal: true);

      expect(console.mayBeChangedBy(manuId), isFalse);
      expect(console.mayBeRemovedBy(manuId), isFalse);
    });

    test('should never be removed by its own holder, even without a global '
        'permission', () {
      expect(lea.mayBeRemovedBy(leaId), isFalse);
      expect(lea.mayBeChangedBy(leaId), isTrue);
    });

    test('should tell the super admin by the global « admins »', () {
      expect(superAdmin.isSuperAdmin, isTrue);
      expect(lea.isSuperAdmin, isFalse);
      expect(
        Administrator(
          id: samId,
          grants: AdminGrants(global: {GlobalPermission.centres}),
          holdsGlobal: true,
        ).isSuperAdmin,
        isFalse,
      );
    });

    test('should have no name, no grant and no global field by default', () {
      final console = Administrator(id: samId);

      expect(console.name, isNull);
      expect(console.grants, AdminGrants.none);
      expect(console.holdsGlobal, isFalse);
    });

    test('should be equal to another holding the same values', () {
      final again = Administrator(
        id: leaId,
        name: nameOf('Léa'),
        grants: grantsInVillefranche({Permission.teams}),
      );

      expect(lea, again);
      expect(lea.hashCode, again.hashCode);
      expect(
        lea,
        isNot(
          Administrator(
            id: samId,
            name: nameOf('Léa'),
            grants: grantsInVillefranche({Permission.teams}),
          ),
        ),
      );
      expect(
        lea,
        isNot(
          Administrator(
            id: leaId,
            name: nameOf('Léo'),
            grants: grantsInVillefranche({Permission.teams}),
          ),
        ),
      );
      expect(
        lea,
        isNot(
          Administrator(
            id: leaId,
            name: nameOf('Léa'),
            grants: grantsInVillefranche({Permission.streets}),
          ),
        ),
      );
      expect(
        lea,
        isNot(
          Administrator(
            id: leaId,
            name: nameOf('Léa'),
            grants: grantsInVillefranche({Permission.teams}),
            holdsGlobal: true,
          ),
        ),
      );
    });

    test('should name itself for a failing test', () {
      expect(
        '$lea',
        'Administrator(uid-lea, Léa, AdminGrants({villefranche: {teams}}, '
            '{}))',
      );
      expect(
        '${Administrator(id: samId, holdsGlobal: true)}',
        'Administrator(uid-sam, -, AdminGrants({}, {}), global)',
      );
    });
  });
}
