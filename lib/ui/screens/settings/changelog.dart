import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tournee_calendriers/ui/l10n/app_localizations.dart';

/// One version of the app as « Nouveautés » shows it (PLAN §5.9): its
/// number, the day it came out and what it brings, in short lines for the
/// members (not commit messages).
///
/// The lines are a function of the translations because every French text
/// lives in `app_fr.arb`: the list below only says which messages belong to
/// which version.
final class Release {
  const Release({
    required this.version,
    required this.date,
    required this.notes,
  });

  /// As in `pubspec.yaml`: « 0.1.0 ».
  final String version;

  /// The day the version came out; only the day counts.
  final DateTime date;

  /// What changed, one line each, in the order shown.
  final List<String> Function(AppLocalizations l10n) notes;
}

/// Every version, newest first. It ships inside the app, so « Nouveautés »
/// works offline. Each release (#37) adds its entry at the top, with the
/// day it is published, and its lines to `app_fr.arb`.
final shippedReleases = [
  Release(
    version: '0.30.0',
    date: DateTime(2026, 12, 22),
    notes: (l10n) => [l10n.release0300Line, l10n.release0300Hatching],
  ),
  Release(
    version: '0.29.0',
    date: DateTime(2026, 11, 30),
    notes: (l10n) => [
      l10n.release0290Centre,
      l10n.release0290Ended,
      l10n.release0290Coverage,
      l10n.release0290Organise,
    ],
  ),
  Release(
    version: '0.28.0',
    date: DateTime(2026, 11, 29),
    notes: (l10n) => [l10n.release0280Centre, l10n.release0280Icon],
  ),
  Release(
    version: '0.27.0',
    date: DateTime(2026, 11, 29),
    notes: (l10n) => [l10n.release0270Icon, l10n.release0270Admins],
  ),
  Release(
    version: '0.26.0',
    date: DateTime(2026, 11, 27),
    notes: (l10n) => [l10n.release0260Permissions, l10n.release0260Delete],
  ),
  Release(
    version: '0.25.1',
    date: DateTime(2026, 11, 27),
    notes: (l10n) => [l10n.release0251NavBar],
  ),
  Release(
    version: '0.25.0',
    date: DateTime(2026, 11, 17),
    notes: (l10n) => [l10n.release0250Contact, l10n.release0250Building],
  ),
  Release(
    version: '0.24.0',
    date: DateTime(2026, 11, 16),
    notes: (l10n) => [l10n.release0240Map],
  ),
  Release(
    version: '0.23.0',
    date: DateTime(2026, 11, 16),
    notes: (l10n) => [l10n.release0230FreeCalendars],
  ),
  Release(
    version: '0.22.0',
    date: DateTime(2026, 11, 15),
    notes: (l10n) => [l10n.release0220TakenOut],
  ),
  Release(
    version: '0.21.0',
    date: DateTime(2026, 11, 14),
    notes: (l10n) => [l10n.release0210Correct, l10n.release0210Forgotten],
  ),
  Release(
    version: '0.20.0',
    date: DateTime(2026, 11, 14),
    notes: (l10n) => [l10n.release0200Card],
  ),
  Release(
    version: '0.19.0',
    date: DateTime(2026, 11, 14),
    notes: (l10n) => [l10n.release0190Lines, l10n.release0190Tap],
  ),
  Release(
    version: '0.18.0',
    date: DateTime(2026, 11, 13),
    notes: (l10n) => [l10n.release0180Pen],
  ),
  Release(
    version: '0.17.0',
    date: DateTime(2026, 11, 13),
    notes: (l10n) => [l10n.release0170Day],
  ),
  Release(
    version: '0.16.1',
    date: DateTime(2026, 11, 13),
    notes: (l10n) => [l10n.release0161Stuck],
  ),
  Release(
    version: '0.16.0',
    date: DateTime(2026, 11, 12),
    notes: (l10n) => [
      l10n.release0160ComeBacks,
      l10n.release0160Reminders,
      l10n.release0160Words,
    ],
  ),
  Release(
    version: '0.15.0',
    date: DateTime(2026, 11, 12),
    notes: (l10n) => [
      l10n.release0150Unsent,
      l10n.release0150Names,
      l10n.release0150Code,
      l10n.release0150Unreadable,
      l10n.release0150Phone,
    ],
  ),
  Release(
    version: '0.14.0',
    date: DateTime(2026, 11, 11),
    notes: (l10n) => [
      l10n.release0140Part,
      l10n.release0140Choose,
      l10n.release0140Others,
      l10n.release0140Map,
    ],
  ),
  Release(
    version: '0.13.0',
    date: DateTime(2026, 11, 11),
    notes: (l10n) => [
      l10n.release0130Names,
      l10n.release0130Communes,
      l10n.release0130Messages,
      l10n.release0130InView,
    ],
  ),
  Release(
    version: '0.12.0',
    date: DateTime(2026, 11, 10),
    notes: (l10n) => [
      l10n.release0120Title,
      l10n.release0120StayOpen,
      l10n.release0120Zone,
      l10n.release0120Tap,
      l10n.release0120Abandon,
    ],
  ),
  Release(
    version: '0.11.0',
    date: DateTime(2026, 11, 10),
    notes: (l10n) => [
      l10n.release0110Sector,
      l10n.release0110SectorButton,
      l10n.release0110MarkInRound,
      l10n.release0110Band,
      l10n.release0110SeveralStreets,
      l10n.release0110Zone,
    ],
  ),
  Release(
    version: '0.10.1',
    date: DateTime(2026, 11, 3),
    notes: (l10n) => [l10n.release0101NoSector],
  ),
  Release(
    version: '0.10.0',
    date: DateTime(2026, 11, 3),
    notes: (l10n) => [
      l10n.release0100Sector,
      l10n.release0100Picker,
      l10n.release0100Refused,
      l10n.release0100Rounds,
      l10n.release0100Calendars,
      l10n.release0100Collecte,
      l10n.release0100Privacy,
    ],
  ),
  Release(
    version: '0.9.0',
    date: DateTime(2026, 11, 2),
    notes: (l10n) => [
      l10n.release090Streets,
      l10n.release090Buttons,
      l10n.release090CaughtUp,
    ],
  ),
  Release(
    version: '0.8.0',
    date: DateTime(2026, 11, 2),
    notes: (l10n) => [
      l10n.release080Icon,
      l10n.release080Dark,
      l10n.release080Privacy,
    ],
  ),
  Release(
    version: '0.7.0',
    date: DateTime(2026, 11, 2),
    notes: (l10n) => [
      l10n.release070Offline,
      l10n.release070Greyed,
      l10n.release070Settings,
    ],
  ),
  Release(
    version: '0.6.0',
    date: DateTime(2026, 11, 1),
    notes: (l10n) => [
      l10n.release060FreeLines,
      l10n.release060CloseCard,
      l10n.release060LeftTeam,
    ],
  ),
  Release(
    version: '0.5.1',
    date: DateTime(2026, 10, 18),
    notes: (l10n) => [
      l10n.release051Lines,
      l10n.release051AddAtOnce,
      l10n.release051TakeFromList,
    ],
  ),
  Release(
    version: '0.5.0',
    date: DateTime(2026, 10, 18),
    notes: (l10n) => [
      l10n.release050Map,
      l10n.release050AddStreets,
      l10n.release050Assignees,
      l10n.release050Tries,
    ],
  ),
  Release(
    version: '0.4.0',
    date: DateTime(2026, 10, 17),
    notes: (l10n) => [l10n.release040LastChangeBy, l10n.release040AdminRevoked],
  ),
  Release(
    version: '0.3.0',
    date: DateTime(2026, 10, 17),
    notes: (l10n) => [l10n.release030DeviceId],
  ),
  Release(
    version: '0.2.0',
    date: DateTime(2026, 10, 17),
    notes: (l10n) => [
      l10n.release020Admins,
      l10n.release020AllSectors,
      l10n.release020Team,
      l10n.release020DeviceId,
    ],
  ),
  Release(
    version: '0.1.0',
    date: DateTime(2026, 10, 16),
    notes: (l10n) => [l10n.release010First],
  ),
];

/// The versions « Nouveautés » lists: [shippedReleases]. A provider only so
/// a widget test can show other versions (`overrideWithValue`) and prove
/// the screen keeps their order.
final changelogProvider = Provider<List<Release>>((ref) => shippedReleases);
