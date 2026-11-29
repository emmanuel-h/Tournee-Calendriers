// The documents a campaign's end and a new campaign write (#39, #176,
// PLAN §5.10, §5.22, §6.2). Pure functions, tested alone.
//
//   sectors/{id}                    { …, currentCampaign: 2027 }   ← switched
//     campaigns/{year}              { startedAt: time, previousYear: 2026,
//                                     endedAt: time, endedBy: uid }  ← once ended
//       streets/{streetId}          ← each street's copy (street_document_mapper)
//   joinCodes/{code}                { …, campaign: 2027 }          ← switched too
import 'package:cloud_firestore/cloud_firestore.dart'
    show FieldValue, Timestamp;
import 'package:tournee_calendriers/domain/sector/campaign_year.dart';
import 'package:tournee_calendriers/domain/sector/member_name.dart';
import 'package:tournee_calendriers/domain/shared/member_id.dart';
import 'package:tournee_calendriers/domain/shared/result.dart';
import 'package:tournee_calendriers/infrastructure/firestore/mappers/stored_values.dart';

/// The document `campaigns/{year}` of a campaign copied from [from].
///
/// Started at the server's time (`serverTimestamp`): it is only told, and
/// the domain has no clock to give (the use case runs on the admin's
/// phone, online by then).
Map<String, Object?> nextCampaignDocument({required CampaignYear from}) => {
  'startedAt': FieldValue.serverTimestamp(),
  'previousYear': from.value,
};

/// The year of the campaign document [id] (`2027`); null when it is not a
/// year the domain takes.
CampaignYear? campaignYearOf(String id) => switch (CampaignYear.parse(id)) {
  Ok(:final value) => value,
  Err() => null,
};

/// The year the secteur stored as [data] works on; null when there is no
/// secteur or no readable year.
CampaignYear? currentCampaignOf(Map<String, Object?>? data) =>
    switch (data?['currentCampaign']) {
      final int year => switch (CampaignYear.create(year)) {
        Ok(:final value) => value,
        Err() => null,
      },
      _ => null,
    };

/// The update of `sectors/{id}` that moves it to [year].
Map<String, Object?> campaignSwitchFields(CampaignYear year) => {
  'currentCampaign': year.value,
};

/// The update of `joinCodes/{code}` that shows [year] to newcomers, in the
/// same write as [campaignSwitchFields] (the security rules require both).
Map<String, Object?> previewCampaignFields(CampaignYear year) => {
  'campaign': year.value,
};

/// The update of `campaigns/{year}` that ends it (« Terminer », PLAN
/// §5.22): who ended it, [by], and when, at the server's time (the
/// security rules want exactly that time: the end needs the network
/// anyway). Also what a secteur created in a CS whose year is ended
/// starts with.
Map<String, Object?> campaignEndFields(MemberId by) => {
  'endedAt': FieldValue.serverTimestamp(),
  'endedBy': by.value,
};

/// The update of `campaigns/{year}` that reopens it (« Rouvrir », PLAN
/// §5.23): both marks of its end removed.
Map<String, Object?> campaignReopenFields() => {
  'endedAt': FieldValue.delete(),
  'endedBy': FieldValue.delete(),
};

/// Whether the campaign stored as [data] is ended: it holds the time of
/// its end. A campaign written before #176 never is.
bool isCampaignEndedIn(Map<String, Object?> data) => data['endedAt'] != null;

/// Who ended the campaign stored as [data] and when (`endedBy`,
/// `endedAt`); null while it is not ended, or when either is missing or
/// unreadable.
({MemberId by, DateTime at})? campaignEndIn(Map<String, Object?>? data) =>
    switch (data) {
      {'endedAt': final Timestamp at, 'endedBy': final String by} => (
        by: MemberId(by),
        at: timeFrom(at),
      ),
      _ => null,
    };

/// The name to show for who ended a campaign: [admin]'s `name` (their
/// `admins/{uid}` document), else [member]'s `displayName` (their member
/// document in the secteur); null when neither holds a name the app takes.
MemberName? enderNameFrom({
  Map<String, Object?>? admin,
  Map<String, Object?>? member,
}) => _nameIn(admin?['name']) ?? _nameIn(member?['displayName']);

MemberName? _nameIn(Object? stored) => switch (stored) {
  final String text => switch (MemberName.create(text)) {
    Ok(:final value) => value,
    Err() => null,
  },
  _ => null,
};
