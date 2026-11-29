import 'package:cloud_firestore/cloud_firestore.dart'
    show FieldValue, Timestamp;
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/admin_document_mapper.dart';

import '../../../support/results.dart';

void main() {
  final villefranche = valueOf(RescueCentre.create('CS Villefranche')).key;
  final gleize = valueOf(RescueCentre.create('CS Gleizé')).key;

  group('adminGrantsFrom', () {
    test('should read the CS grants and the global permissions', () {
      final grants = adminGrantsFrom({
        'name': 'Manu',
        'centres': {
          'villefranche': ['campaign', 'sectors', 'teams', 'streets'],
          'gleize': ['teams'],
        },
        'global': ['admins', 'centres'],
      });

      expect(
        grants,
        AdminGrants(
          centres: {
            villefranche: Permission.values.toSet(),
            gleize: {Permission.teams},
          },
          global: {GlobalPermission.admins, GlobalPermission.centres},
        ),
      );
    });

    test('should give nothing for no document', () {
      expect(adminGrantsFrom(null), AdminGrants.none);
    });

    test('should give nothing for a document of before PLAN §5.23, with no '
        'field', () {
      expect(adminGrantsFrom({}), AdminGrants.none);
    });

    test('should skip a permission, a global permission or a CS it does not '
        'know, keeping the others', () {
      final grants = adminGrantsFrom({
        'centres': {
          'villefranche': ['teams', 'super', 7, null],
          'Gleizé': ['teams'],
          'anse': 'teams',
        },
        'global': ['admins', 'everything', true],
      });

      expect(
        grants,
        AdminGrants(
          centres: {
            villefranche: {Permission.teams},
          },
          global: {GlobalPermission.admins},
        ),
      );
    });

    test('should give nothing for fields of another shape', () {
      expect(
        adminGrantsFrom({
          'centres': ['villefranche'],
          'global': 'admins',
        }),
        AdminGrants.none,
      );
    });
  });

  group('administratorFrom', () {
    test('should read the name, the grants and the id', () {
      final admin = administratorFrom('k3Jx9vQe2LmT8pWzR1cYb6NdHa4s', {
        'name': 'Léa',
        'addedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 20, 8)),
        'addedBy': 'uid-manu',
        'centres': {
          'villefranche': ['teams', 'streets'],
        },
      });

      expect(
        admin,
        Administrator(
          id: MemberId('k3Jx9vQe2LmT8pWzR1cYb6NdHa4s'),
          name: valueOf(MemberName.create('Léa')),
          grants: AdminGrants(
            centres: {
              villefranche: {Permission.teams, Permission.streets},
            },
          ),
        ),
      );
    });

    test('should tell a document holding a `global` field, whatever is in '
        'it', () {
      final superAdmin = administratorFrom('manu', {
        'global': ['admins'],
      });
      final empty = administratorFrom('sam', {'global': <String>[]});

      expect(superAdmin.holdsGlobal, isTrue);
      expect(superAdmin.isSuperAdmin, isTrue);
      expect(empty.holdsGlobal, isTrue);
      expect(empty.grants, AdminGrants.none);
    });

    test('should have no name for a console document without one, or with '
        'one the app would not write', () {
      for (final data in [
        <String, Object?>{},
        {'name': '   '},
        {'name': 'L' * 31},
        {'name': 12},
      ]) {
        final admin = administratorFrom('sam', data);

        expect(admin.name, isNull, reason: '$data');
        expect(admin.holdsGlobal, isFalse, reason: '$data');
      }
    });

    test('should take a name of 30 characters', () {
      expect(
        administratorFrom('sam', {'name': 'L' * 30}).name,
        valueOf(MemberName.create('L' * 30)),
      );
    });
  });

  group('centresDocument', () {
    test('should store each CS under its key, the permissions in order', () {
      expect(
        centresDocument(
          AdminGrants(
            centres: {
              villefranche: {Permission.streets, Permission.campaign},
              gleize: Permission.values.toSet(),
            },
            global: {GlobalPermission.admins},
          ),
        ),
        {
          'gleize': ['campaign', 'sectors', 'teams', 'streets'],
          'villefranche': ['campaign', 'streets'],
        },
      );
    });

    test('should sort the keys, so the same grants make the same map', () {
      final stored = centresDocument(
        AdminGrants(
          centres: {
            villefranche: {Permission.teams},
            gleize: {Permission.sectors},
          },
        ),
      );

      expect(stored.keys, ['gleize', 'villefranche']);
    });

    test('should be empty for no CS', () {
      expect(
        centresDocument(AdminGrants(global: {GlobalPermission.centres})),
        isEmpty,
      );
    });
  });

  group('newAdminDocument', () {
    test('should hold exactly the fields the rules take, the times the '
        'server\'s', () {
      final stored = newAdminDocument(
        name: valueOf(MemberName.create('Léa')),
        grants: AdminGrants(
          centres: {
            villefranche: {Permission.teams},
          },
          global: {GlobalPermission.admins},
        ),
        by: MemberId('uid-manu'),
      );

      expect(stored, {
        'name': 'Léa',
        'addedAt': FieldValue.serverTimestamp(),
        'addedBy': 'uid-manu',
        'updatedAt': FieldValue.serverTimestamp(),
        'centres': {
          'villefranche': ['teams'],
        },
      });
    });
  });

  group('changedAdminDocument', () {
    test('should replace the name, the CS and the time, keeping the rest', () {
      final addedAt = Timestamp.fromDate(DateTime.utc(2026, 11, 20, 8));
      final stored = changedAdminDocument(
        {
          'name': 'Léa',
          'addedAt': addedAt,
          'addedBy': 'uid-manu',
          'updatedAt': addedAt,
          'centres': {
            'villefranche': ['teams'],
          },
          'global': ['centres'],
        },
        name: valueOf(MemberName.create('Léa B.')),
        grants: AdminGrants(
          centres: {
            gleize: {Permission.campaign},
          },
          global: {GlobalPermission.admins},
        ),
      );

      expect(stored, {
        'name': 'Léa B.',
        'addedAt': addedAt,
        'addedBy': 'uid-manu',
        'updatedAt': FieldValue.serverTimestamp(),
        'centres': {
          'gleize': ['campaign'],
        },
        'global': ['centres'],
      });
    });

    test('should name a console document that had no name', () {
      expect(
        changedAdminDocument(
          {
            'global': ['admins'],
          },
          name: valueOf(MemberName.create('Manu')),
          grants: AdminGrants.none,
        ),
        {
          'global': ['admins'],
          'name': 'Manu',
          'updatedAt': FieldValue.serverTimestamp(),
          'centres': <String, Object?>{},
        },
      );
    });
  });
}
