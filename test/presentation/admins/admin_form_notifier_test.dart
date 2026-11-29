import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test/test.dart';
import 'package:tournee_calendriers/domain/sector/admin_grants.dart';
import 'package:tournee_calendriers/domain/sector/administrator.dart';
import 'package:tournee_calendriers/domain/sector/permission.dart';
import 'package:tournee_calendriers/domain/sector/rescue_centre.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_notifier.dart';
import 'package:tournee_calendriers/presentation/admins/admin_form_state.dart';
import 'package:tournee_calendriers/presentation/admins/admins_state.dart';
import 'package:tournee_calendriers/presentation/dependencies.dart';

import '../../domain/sector/sector_fixtures.dart';
import '../../support/fakes/fake_admin_directory.dart';
import '../../support/fakes/fake_member_account.dart';
import 'admins_notifier_test.dart' show csGleize, leaAdmin, manuSuper;

/// Léa's phone, as she reads it in Paramètres.
const leaPhone = 'k3Jx9vQe2LmT8pWzR1cYb6NdHa4s';

void main() {
  late FakeAdminDirectory admins;
  late FakeMemberAccount account;
  late ProviderContainer container;

  final known = [csGleize, csVillefranche];

  setUp(() {
    admins = FakeAdminDirectory([manuSuper, leaAdmin]);
    account = FakeMemberAccount(signedInMember: manuId);
    container = ProviderContainer(
      overrides: [
        adminDirectoryProvider.overrideWithValue(admins),
        memberAccountProvider.overrideWithValue(account),
      ],
    );
    addTearDown(container.dispose);
  });

  /// The form of [subject], kept alive as its screen keeps it.
  ({AdminFormNotifier notifier, AdminFormState Function() state}) form(
    AdminFormSubject subject,
  ) {
    final provider = adminFormProvider(subject);
    container.listen(provider, (_, _) {});
    return (
      notifier: container.read(provider.notifier),
      state: () => container.read(provider),
    );
  }

  group('a new administrator', () {
    test('should start empty, every known CS to add', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      expect(state().isNew, isTrue);
      expect(state().editedName, isNull);
      expect(state().identifier, '');
      expect(state().name, '');
      expect(state().sections, isEmpty);
      expect(state().addable, known);
      expect(state().canSave, isFalse);
      expect(state().identifierProblem, isNull);
      expect(state().lastFour, isNull);
    });

    test('should show the four last characters of a pasted identifier', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      notifier.setIdentifier(' $leaPhone\n');

      expect(state().lastFour, 'Ha4s');
      expect(state().identifierProblem, isNull);
    });

    test('should say a text is no identifier', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      notifier
        ..setIdentifier('k3Jx9')
        ..setName('Nina');

      expect(state().identifierProblem, DeviceIdentifierFailure.malformed);
      expect(state().lastFour, isNull);
      expect(state().canSave, isFalse);
    });

    test('should be saved once the identifier and the name are valid', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      notifier.setIdentifier(leaPhone);
      expect(state().canSave, isFalse);
      notifier.setName('  Nina ');

      expect(state().canSave, isTrue);
      expect(state().validName, nameOf('Nina'));
    });

    test('should refuse a name of 31 characters, and take 30', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));
      notifier.setIdentifier(leaPhone);

      notifier.setName('N' * 31);
      expect(state().nameTooLong, isTrue);
      expect(state().canSave, isFalse);

      notifier.setName('N' * 30);
      expect(state().nameTooLong, isFalse);
      expect(state().canSave, isTrue);
    });

    test('should not say a blank name is too long', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      notifier.setName('   ');

      expect(state().nameTooLong, isFalse);
      expect(state().validName, isNull);
    });

    test('should add a CS with no permission, and take it from the ones to '
        'add', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      notifier.addCentre(csVillefranche);

      expect(state().sections, [
        CentreSection(
          key: csVillefranche.key,
          name: 'CS Villefranche',
          permissions: const {},
        ),
      ]);
      expect(state().addable, [csGleize]);
    });

    test('should add a CS only once', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));

      notifier
        ..addCentre(csGleize)
        ..addCentre(csGleize);

      expect(state().sections.map((s) => s.key), [csGleize.key]);
    });

    test('should tick and untick a permission in one CS only', () {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));
      notifier
        ..addCentre(csVillefranche)
        ..addCentre(csGleize);

      notifier.toggle(csGleize.key, Permission.teams);
      expect(state().sections[1].permissions, {Permission.teams});
      expect(state().sections[0].permissions, isEmpty);

      notifier.toggle(csGleize.key, Permission.teams);
      expect(state().sections[1].permissions, isEmpty);
    });

    test(
      'should tick the four with « Tout », and untick them once all are',
      () {
        final (:notifier, :state) = form(AdminFormSubject(centres: known));
        notifier
          ..addCentre(csGleize)
          ..toggle(csGleize.key, Permission.sectors);

        notifier.toggleAll(csGleize.key);
        expect(state().sections.single.permissions, Permission.values.toSet());
        expect(state().sections.single.all, isTrue);

        notifier.toggleAll(csGleize.key);
        expect(state().sections.single.permissions, isEmpty);
        expect(state().sections.single.all, isFalse);
      },
    );

    test(
      'should add the administrator with their CS, then say saved',
      () async {
        final (:notifier, :state) = form(AdminFormSubject(centres: known));
        notifier
          ..setIdentifier(leaPhone)
          ..setName('Nina')
          ..addCentre(csVillefranche)
          ..addCentre(csGleize)
          ..toggleAll(csVillefranche.key)
          ..toggle(csGleize.key, Permission.teams);

        await notifier.save();

        expect(admins.added, [
          (
            Administrator(
              id: MemberId(leaPhone),
              name: nameOf('Nina'),
              grants: AdminGrants(
                centres: {
                  csVillefranche.key: Permission.values.toSet(),
                  csGleize.key: {Permission.teams},
                },
              ),
            ),
            manuId,
          ),
        ]);
        expect(state().saved, isTrue);
        expect(state().saving, isFalse);
        expect(state().failure, isNull);
      },
    );

    test('should be saving until the server answers, the button off', () async {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));
      notifier
        ..setIdentifier(leaPhone)
        ..setName('Nina');
      admins.gate = Completer<void>();

      final saving = notifier.save();
      expect(state().saving, isTrue);
      expect(state().canSave, isFalse);
      admins.gate!.complete();
      await saving;

      expect(state().saving, isFalse);
    });

    test('should say an identifier is already an administrator\'s, until the '
        'next change', () async {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));
      notifier
        ..setIdentifier('uidLea'.padRight(20, 'x'))
        ..setName('Léa');
      admins.admins[MemberId('uidLea'.padRight(20, 'x'))] = leaAdmin;

      await notifier.save();

      expect(state().failure, AdminsProblem.alreadyAdmin);
      expect(state().saved, isFalse);
      expect(state().saving, isFalse);
      notifier.setName('Léa B.');
      expect(state().failure, isNull);
    });

    test('should send nothing while it cannot be saved', () async {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));
      notifier.setName('Nina');

      await notifier.save();

      expect(admins.added, isEmpty);
      expect(state().saving, isFalse);
    });

    test('should clear a failure on each change', () async {
      final (:notifier, :state) = form(AdminFormSubject(centres: known));
      admins.offline = true;
      notifier
        ..setIdentifier(leaPhone)
        ..setName('Nina');

      Future<void> failAgain() async {
        await notifier.save();
        expect(state().failure, AdminsProblem.noNetwork);
      }

      await failAgain();
      notifier.setIdentifier('${leaPhone}x');
      expect(state().failure, isNull);
      await failAgain();
      notifier.addCentre(csGleize);
      expect(state().failure, isNull);
      await failAgain();
      notifier.toggle(csGleize.key, Permission.teams);
      expect(state().failure, isNull);
    });
  });

  group('« Modifier »', () {
    test('should start from the administrator, their CS named', () {
      final (:notifier, :state) = form(
        AdminFormSubject(admin: leaAdmin, centres: [csVillefranche]),
      );

      expect(state().isNew, isFalse);
      expect(state().editedName, 'Léa');
      expect(state().identifier, 'uid-lea');
      expect(state().name, 'Léa');
      expect(state().sections, [
        CentreSection(
          key: csVillefranche.key,
          name: 'CS Villefranche',
          permissions: Permission.values.toSet(),
        ),
        // A CS the app does not list is named by its key.
        CentreSection(
          key: csGleize.key,
          name: 'gleize',
          permissions: const {Permission.teams},
        ),
      ]);
      expect(state().addable, isEmpty);
    });

    test('should name the title of an unnamed one by its identifier', () {
      final (:notifier, :state) = form(
        AdminFormSubject(
          admin: Administrator(id: MemberId(leaPhone)),
          centres: known,
        ),
      );

      expect(state().editedName, 'k3Jx…a4s');
      expect(state().name, '');
      expect(state().canSave, isFalse);
    });

    test('should keep the identifier as it is', () {
      final (:notifier, :state) = form(
        AdminFormSubject(admin: leaAdmin, centres: known),
      );

      notifier.setIdentifier(leaPhone);

      expect(state().identifier, 'uid-lea');
    });

    test('should save the new name and CS, a CS left empty dropped', () async {
      final (:notifier, :state) = form(
        AdminFormSubject(admin: leaAdmin, centres: known),
      );
      notifier
        ..setName('Léa B.')
        ..toggleAll(csVillefranche.key);

      await notifier.save();

      expect(admins.changed, [
        (
          leaId,
          nameOf('Léa B.'),
          AdminGrants(
            centres: {
              csGleize.key: {Permission.teams},
            },
          ),
        ),
      ]);
      expect(state().saved, isTrue);
    });

    test('should let the super admin save their own CS grants', () async {
      final (:notifier, :state) = form(
        AdminFormSubject(admin: manuSuper, centres: known),
      );
      notifier
        ..addCentre(csGleize)
        ..toggle(csGleize.key, Permission.campaign);

      await notifier.save();

      expect(admins.changed.single.$1, manuId);
      expect(admins.changed.single.$3.inCentre(csGleize.key), {
        Permission.campaign,
      });
      expect(state().saved, isTrue);
    });

    test('should say the administrator was removed meanwhile', () async {
      final (:notifier, :state) = form(
        AdminFormSubject(admin: leaAdmin, centres: known),
      );
      admins.admins.remove(leaId);

      await notifier.save();

      expect(state().failure, AdminsProblem.gone);
      expect(state().saved, isFalse);
    });
  });

  test('should not touch a form closed before the server answered', () async {
    final subject = AdminFormSubject(centres: known);
    final provider = adminFormProvider(subject);
    final listening = container.listen(provider, (_, _) {});
    container.read(provider.notifier)
      ..setIdentifier(leaPhone)
      ..setName('Nina');
    admins.gate = Completer<void>();

    final saving = container.read(provider.notifier).save();
    listening.close();
    await pumpEventQueue();
    admins.gate!.complete();
    await saving;

    expect(admins.admins.containsKey(MemberId(leaPhone)), isTrue);
  });

  group('the values', () {
    test('should tell subjects apart by administrator and centres', () {
      expect(
        AdminFormSubject(admin: leaAdmin, centres: known),
        AdminFormSubject(admin: leaAdmin, centres: known),
      );
      expect(
        AdminFormSubject(admin: leaAdmin, centres: known).hashCode,
        AdminFormSubject(admin: leaAdmin, centres: known).hashCode,
      );
      expect(
        AdminFormSubject(admin: leaAdmin, centres: known),
        isNot(AdminFormSubject(centres: known)),
      );
      expect(
        AdminFormSubject(centres: known),
        isNot(AdminFormSubject(centres: [csGleize])),
      );
    });

    test('should tell sections apart by key, name and permissions', () {
      CentreSection section({
        RescueCentreKey? key,
        String name = 'CS Gleizé',
        Set<Permission> permissions = const {Permission.teams},
      }) => CentreSection(
        key: key ?? csGleize.key,
        name: name,
        permissions: permissions,
      );

      expect(section(), section());
      expect(section().hashCode, section().hashCode);
      expect(section(), isNot(section(key: csVillefranche.key)));
      expect(section(), isNot(section(name: 'Gleizé')));
      expect(section(), isNot(section(permissions: {Permission.streets})));
      expect(
        section(),
        isNot(section(permissions: {Permission.teams, Permission.streets})),
      );
    });
  });
}
