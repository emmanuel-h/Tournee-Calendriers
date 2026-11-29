// A new campaign (#39, PLAN §5.10, « A new campaign » in §8.2), as
// FirestoreCampaignStore writes it for an admin: the end of the current
// year (#176, PLAN §5.22), then the later campaign's document and the
// copies of the current streets (a few per batch), then `currentCampaign`
// moved forward with the join preview, then the past years no longer kept
// deleted. The year ended keeps its setup editable by the admins with
// « Rues » alone and refuses its marks, tournées and dons; the year left is
// frozen for everyone.
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  deleteField,
  doc,
  increment,
  runTransaction,
  serverTimestamp,
  setDoc,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';
import {
  activeMemberDoc,
  adminDoc,
  at,
  buildingEntry,
  campaignDoc,
  campaignPath,
  code,
  doorEntry,
  endedCampaignDoc,
  houseEntry,
  housesPerWrite,
  lea,
  manu,
  newStreetDoc,
  phoneOf,
  previewDoc,
  roundDoc,
  roundsPath,
  rulesEnvironment,
  sam,
  sectorDoc,
  sectorPath,
  seed,
  seedTeam,
  streetDoc,
  streetsPath,
  threePm,
  twoPm,
  updateFields,
  writeInChunks,
} from './support.mjs';

let env;

before(async () => {
  env = await rulesEnvironment('demo-campaigns');
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await seedTeam(env);
});

const next = `${sectorPath}/campaigns/2027`;
const nextStreets = `${next}/streets`;

/** nextCampaignDocument: the campaign 2027, copied from 2026. */
const nextCampaignDoc = (overrides = {}) => ({
  startedAt: at('2027-09-01T08:00:00Z'),
  previousYear: 2026,
  ...overrides,
});

/**
 * streetToDocument of Rue Nationale's copy (`Street.forNextCampaign`):
 * the same street, every shown number to do and unstamped, the building
 * laid out the same with its doors to do, the numbers of the Corbeille
 * (14, 14ter) left behind.
 */
const copyDoc = (overrides = {}) => {
  const source = streetDoc();
  return {
    ...source,
    houses: {
      4: houseEntry(4),
      '4bis': houseEntry(4, { sfx: 'bis' }),
      6: houseEntry(6),
      8: {
        ...source.houses[8],
        dwellings: {
          'A0-Gauche': { status: 'TO_DO', comeBack: null, by: null, at: null },
          'A0-Porte 1.2': { status: 'TO_DO', comeBack: null, by: null, at: null },
        },
      },
    },
    ...overrides,
  };
};

/**
 * [uid] writes the campaign 2027 (unless [withCampaign] is false) and the
 * copies [copies] (`{ id: document }`) in one batch, as the adapter's
 * first batch does.
 */
function writeCopies(uid, copies = { nationale: copyDoc() }, { withCampaign = true, year = '2027' } = {}) {
  const db = phoneOf(env, uid);
  const batch = writeBatch(db);
  if (withCampaign) batch.set(doc(db, `${sectorPath}/campaigns/${year}`), nextCampaignDoc());
  for (const [id, data] of Object.entries(copies)) {
    batch.set(doc(db, `${sectorPath}/campaigns/${year}/streets/${id}`), data);
  }
  return batch.commit();
}

/**
 * [uid] moves the secteur to [year] with its join preview in one batch,
 * as the adapter's transaction does (unless [withPreview] is false).
 */
function startCampaign(uid, year = 2027, { withPreview = true } = {}) {
  const db = phoneOf(env, uid);
  const batch = writeBatch(db);
  batch.update(doc(db, sectorPath), { currentCampaign: year });
  if (withPreview) batch.update(doc(db, `joinCodes/${code}`), { campaign: year });
  return batch.commit();
}

/** The campaign 2026 ended by Sam, as « Terminer » leaves it. */
const endCurrentYear = () => seed(env, campaignPath, endedCampaignDoc(sam));

describe('a later campaign', () => {
  beforeEach(endCurrentYear);

  it('should let an admin, member or not, create the next year copied from the current one', async () => {
    await assertSucceeds(setDoc(doc(phoneOf(env, sam), next), nextCampaignDoc()));
    await assertSucceeds(
      setDoc(doc(phoneOf(env, manu), `${sectorPath}/campaigns/2028`), nextCampaignDoc()),
    );
  });

  it('should refuse a member who is not an admin', async () => {
    await assertFails(setDoc(doc(phoneOf(env, lea), next), nextCampaignDoc()));
  });

  it('should refuse it while the current year is not ended (#176)', async () => {
    await seed(env, campaignPath, campaignDoc());

    await assertFails(setDoc(doc(phoneOf(env, sam), next), nextCampaignDoc()));
  });

  it('should refuse a year that is not after the current one', async () => {
    await assertFails(
      setDoc(doc(phoneOf(env, sam), `${sectorPath}/campaigns/2025`), nextCampaignDoc()),
    );
    await assertFails(
      setDoc(doc(phoneOf(env, sam), `${sectorPath}/campaigns/2026`), nextCampaignDoc()),
    );
  });

  it('should refuse an id that is not a year', async () => {
    await assertFails(
      setDoc(doc(phoneOf(env, sam), `${sectorPath}/campaigns/next`), nextCampaignDoc()),
    );
    await assertFails(
      setDoc(doc(phoneOf(env, sam), `${sectorPath}/campaigns/20270`), nextCampaignDoc()),
    );
  });

  it('should refuse a previous year that is not the current one, a start that is no time, another field', async () => {
    for (const data of [
      nextCampaignDoc({ previousYear: null }),
      nextCampaignDoc({ previousYear: 2025 }),
      nextCampaignDoc({ startedAt: '2027-09-01' }),
      nextCampaignDoc({ streets: 60 }),
    ]) {
      await assertFails(setDoc(doc(phoneOf(env, sam), next), data));
    }
  });
});

describe('copying the streets', () => {
  beforeEach(endCurrentYear);

  it('should let an admin copy a street of the current campaign with the new campaign', async () => {
    await assertSucceeds(writeCopies(sam));
  });

  it('should let an admin copy into a campaign written before, and copy a street again', async () => {
    await assertSucceeds(writeCopies(sam));

    await assertSucceeds(writeCopies(manu, { nationale: copyDoc() }, { withCampaign: false }));
  });

  it('should refuse a copy without its campaign, or by a member who is not an admin', async () => {
    await assertFails(writeCopies(sam, { nationale: copyDoc() }, { withCampaign: false }));
    await assertFails(writeCopies(lea));
  });

  it('should refuse a copy of a street the current campaign does not have', async () => {
    await assertFails(writeCopies(sam, { other: copyDoc() }));
  });

  it('should refuse a copy of a street in the Corbeille, or put in the Corbeille', async () => {
    await assertFails(
      writeCopies(sam, { nationale: copyDoc({ deletedAt: threePm, deletedBy: sam }) }),
    );
    await seed(env, `${streetsPath}/nationale`, streetDoc({ deletedAt: threePm, deletedBy: lea }));
    await assertFails(writeCopies(sam));
  });

  it('should refuse a copy with another name, commune or BAN id', async () => {
    for (const data of [
      copyDoc({ name: 'Rue Gambetta' }),
      copyDoc({ communeName: 'Gleizé' }),
      copyDoc({ communeCode: '69092' }),
      copyDoc({ banId: '69264_0610' }),
    ]) {
      await assertFails(writeCopies(sam, { nationale: data }));
    }
  });

  it('should refuse a copy holding a number the street does not have', async () => {
    const houses = { ...copyDoc().houses, 10: houseEntry(10) };
    await assertFails(writeCopies(sam, { nationale: copyDoc({ houses }) }));
  });

  it('should accept a copy held in part, and refuse a part that is not one', async () => {
    const part = { odd: 'none', even: [2, 30] };
    await assertSucceeds(writeCopies(sam, { nationale: copyDoc({ part }) }));
    await assertFails(
      writeCopies(sam, { nationale: copyDoc({ part: { odd: 'some', even: 'all' } }) }),
    );
  });

  it('should refuse a field the street document does not have', async () => {
    await assertFails(writeCopies(sam, { nationale: copyDoc({ note: 'Mme Martin' }) }));
    await assertFails(writeCopies(sam, { nationale: copyDoc({ assignees: [] }) }));
  });

  it('should refuse a copy into the current or a past campaign', async () => {
    await assertFails(writeCopies(sam, { nationale: copyDoc() }, { year: '2026', withCampaign: false }));
    await seed(env, `${sectorPath}/campaigns/2025`, campaignDoc());
    await assertFails(writeCopies(sam, { nationale: copyDoc() }, { year: '2025', withCampaign: false }));
  });

  it('should accept as many copies in a batch as the adapter sends (copiesPerBatch)', async () => {
    // Each copy reads its own street of the current campaign, and a batch
    // may read at most 20 documents: the admin, the secteur, the campaign
    // and 15 streets fit.
    const copies = {};
    for (let i = 0; i < 15; i += 1) {
      await seed(env, `${streetsPath}/street${i}`, streetDoc());
      copies[`street${i}`] = copyDoc();
    }

    await assertSucceeds(writeCopies(sam, copies));
  });
});

describe('starting the campaign', () => {
  beforeEach(async () => {
    await endCurrentYear();
    await seed(env, next, nextCampaignDoc());
    await seed(env, `${nextStreets}/nationale`, copyDoc());
  });

  it('should let an admin, member or not, move the secteur to the next year with its preview', async () => {
    await assertSucceeds(startCampaign(sam));
  });

  it('should let an admin move a secteur to any later year holding its copies', async () => {
    await seed(env, sectorPath, sectorDoc({ currentCampaign: 2025 }));
    await seed(env, `joinCodes/${code}`, previewDoc({ campaign: 2025 }));
    await seed(env, `${sectorPath}/campaigns/2025`, endedCampaignDoc(sam));
    await seed(env, next, nextCampaignDoc({ previousYear: 2025 }));

    await assertSucceeds(startCampaign(manu));
  });

  it('should refuse it while the year left is not ended (#176)', async () => {
    await seed(env, campaignPath, campaignDoc());

    await assertFails(startCampaign(sam));
  });

  it('should refuse a member who is not an admin', async () => {
    await assertFails(startCampaign(lea));
  });

  it('should refuse a year without its campaign, or copied from another year', async () => {
    await assertFails(startCampaign(sam, 2028));
    await seed(env, `${sectorPath}/campaigns/2028`, nextCampaignDoc({ previousYear: 2025 }));
    await assertFails(startCampaign(sam, 2028));
  });

  it('should refuse going back, or staying on the same year', async () => {
    await seed(env, `${sectorPath}/campaigns/2025`, nextCampaignDoc({ previousYear: 2026 }));
    await assertFails(startCampaign(sam, 2025));
    await assertFails(startCampaign(sam, 2026));
  });

  it('should refuse a year past 2099', async () => {
    await seed(env, sectorPath, sectorDoc({ currentCampaign: 2099 }));
    await seed(env, `${sectorPath}/campaigns/2100`, nextCampaignDoc({ previousYear: 2099 }));
    await assertFails(startCampaign(sam, 2100));
  });

  it('should refuse a move without the preview, or another field with it', async () => {
    await assertFails(startCampaign(sam, 2027, { withPreview: false }));
    const db = phoneOf(env, sam);
    const batch = writeBatch(db);
    batch.update(doc(db, sectorPath), { currentCampaign: 2027, number: 50 });
    batch.update(doc(db, `joinCodes/${code}`), { campaign: 2027 });
    await assertFails(batch.commit());
  });

  it('should refuse the preview changed alone, or anything but its year', async () => {
    await assertFails(updateDoc(doc(phoneOf(env, sam), `joinCodes/${code}`), { campaign: 2027 }));
    const db = phoneOf(env, sam);
    const batch = writeBatch(db);
    batch.update(doc(db, sectorPath), { currentCampaign: 2027 });
    batch.update(doc(db, `joinCodes/${code}`), { campaign: 2027, number: 50 });
    await assertFails(batch.commit());
  });
});

/** [uid] ends the campaign [year] (2026) as FirestoreCampaignStore does. */
const endYear = (uid, year = 2026, fields = {}) =>
  updateDoc(doc(phoneOf(env, uid), `${sectorPath}/campaigns/${year}`), {
    endedAt: serverTimestamp(),
    endedBy: uid,
    ...fields,
  });

/** [uid] reopens the campaign [year] (2026) as FirestoreCampaignStore does. */
const reopenYear = (uid, year = 2026, fields = {}) =>
  updateDoc(doc(phoneOf(env, uid), `${sectorPath}/campaigns/${year}`), {
    endedAt: deleteField(),
    endedBy: deleteField(),
    ...fields,
  });

describe('ending the year (#176)', () => {
  it('should let an admin with « Campagne », member or not, end the current year', async () => {
    await assertSucceeds(endYear(sam));
  });

  it('should let the super admin holding « Campagne » end it', async () => {
    await assertSucceeds(endYear(manu));
  });

  it('should refuse a member who is not an admin', async () => {
    await assertFails(endYear(lea));
  });

  it('should refuse ending it twice: the first end stays', async () => {
    await seed(env, campaignPath, endedCampaignDoc(manu));

    await assertFails(endYear(sam));
  });

  it("should refuse an end stamped with someone else, or at another time than the server's", async () => {
    await assertFails(endYear(sam, 2026, { endedBy: manu }));
    await assertFails(endYear(sam, 2026, { endedAt: threePm }));
  });

  it('should refuse half an end, or another field with it', async () => {
    await assertFails(
      updateDoc(doc(phoneOf(env, sam), campaignPath), { endedAt: serverTimestamp() }),
    );
    await assertFails(updateDoc(doc(phoneOf(env, sam), campaignPath), { endedBy: sam }));
    await assertFails(endYear(sam, 2026, { previousYear: 2025 }));
    await assertFails(endYear(sam, 2026, { note: 'fini' }));
  });

  it('should refuse ending a year the secteur does not work on', async () => {
    await seed(env, `${sectorPath}/campaigns/2025`, campaignDoc());
    await seed(env, next, nextCampaignDoc());

    await assertFails(endYear(sam, 2025));
    await assertFails(endYear(sam, 2027));
  });
});

describe('reopening the year (#176)', () => {
  beforeEach(endCurrentYear);

  it('should let an admin with « Campagne », member or not, reopen it', async () => {
    await assertSucceeds(reopenYear(sam));
  });

  it('should let the super admin holding « Campagne » in the CS reopen it', async () => {
    await assertSucceeds(reopenYear(manu));
  });

  it('should refuse an admin without « Campagne » in the CS', async () => {
    await seed(env, 'admins/rose', adminDoc('Rose', { villefranche: ['sectors', 'teams', 'streets'] }));

    await assertFails(reopenYear('rose'));
  });

  it('should refuse a member who is not an admin', async () => {
    await assertFails(reopenYear(lea));
  });

  it('should refuse a year that is not ended', async () => {
    await seed(env, campaignPath, campaignDoc());

    await assertFails(reopenYear(manu));
  });

  it('should refuse half a reopening, or another field with it', async () => {
    await assertFails(
      updateDoc(doc(phoneOf(env, manu), campaignPath), { endedAt: deleteField() }),
    );
    await assertFails(
      updateDoc(doc(phoneOf(env, manu), campaignPath), { endedBy: deleteField() }),
    );
    await assertFails(reopenYear(manu, 2026, { previousYear: 2025 }));
  });

  it('should refuse reopening the year left once the next one started', async () => {
    await seed(env, next, nextCampaignDoc());
    await seed(env, sectorPath, sectorDoc({ currentCampaign: 2027 }));
    await seed(env, `joinCodes/${code}`, previewDoc({ campaign: 2027 }));

    await assertFails(reopenYear(manu));
  });
});

describe('a new secteur in a CS whose year is ended (#176)', () => {
  /**
   * [uid] creates Secteur 12 as FirestoreSectorRepository.add does, its
   * first campaign as [campaign] says.
   */
  function createSector(uid, campaign) {
    const db = phoneOf(env, uid);
    return runTransaction(db, async (transaction) => {
      await transaction.get(doc(db, 'sectorKeys/villefranche_12'));
      transaction
        .set(doc(db, 'sectorKeys/villefranche_12'), { sectorId: 't12' })
        .set(doc(db, 'joinCodes/M4N8RT'), previewDoc({ sectorId: 't12', number: 12 }))
        .set(doc(db, 'sectors/t12'), sectorDoc({ number: 12, joinCode: 'M4N8RT', createdBy: uid }))
        .set(doc(db, `sectors/t12/members/${uid}`), activeMemberDoc('Sam', uid))
        .set(doc(db, 'sectors/t12/names/sam'), { member: uid })
        .set(doc(db, 'sectors/t12/campaigns/2026'), campaign);
    });
  }

  it('should accept its first campaign ended by its creator', async () => {
    await assertSucceeds(
      createSector(sam, { ...campaignDoc(), endedAt: serverTimestamp(), endedBy: sam }),
    );
  });

  it('should still accept it running, as the previous app writes it', async () => {
    await assertSucceeds(createSector(sam, campaignDoc()));
  });

  for (const [what, campaign] of [
    ['stamped with someone else', () => ({ ...campaignDoc(), endedAt: serverTimestamp(), endedBy: manu })],
    ['at another time than the server\'s', () => ({ ...campaignDoc(), endedAt: twoPm, endedBy: sam })],
    ['half', () => ({ ...campaignDoc(), endedBy: sam })],
  ]) {
    it(`should refuse an end ${what}`, async () => {
      await assertFails(createSector(sam, campaign()));
    });
  }
});

describe('a year ended (#176): the setup stays with the admins, the marks go', () => {
  beforeEach(endCurrentYear);

  const nationale = (uid = lea) => doc(phoneOf(env, uid), `${streetsPath}/nationale`);

  /** The fields a house mark writes (HouseMarked). */
  const mark = (label, status, by = lea) => [
    [['houses', label, 'status'], status],
    [['houses', label, 'comeBack'], null],
    [['houses', label, 'by'], by],
    [['houses', label, 'at'], threePm],
  ];

  it('should refuse a mark of a house, from a member or an admin', async () => {
    await assertFails(updateFields(nationale(), mark('4bis', 'DONE')));
    await assertFails(updateFields(nationale(sam), mark('4bis', 'DONE', sam)));
  });

  it('should refuse taking a mark back, a « repasser » time, a calendar more', async () => {
    await assertFails(updateFields(nationale(), mark('4', 'TO_DO')));
    await assertFails(
      updateFields(nationale(), [
        [['houses', '4bis', 'status'], 'COME_BACK'],
        [['houses', '4bis', 'comeBack'], '2026-11-07T18'],
        [['houses', '4bis', 'by'], lea],
        [['houses', '4bis', 'at'], threePm],
      ]),
    );
    await assertFails(
      updateFields(nationale(), [
        [['houses', '4', 'calendars'], 2],
        [['houses', '4', 'by'], lea],
        [['houses', '4', 'at'], threePm],
      ]),
    );
  });

  it("should refuse a mark of a door, and a building's own « repasser »", async () => {
    await assertFails(
      updateFields(nationale(), [
        [['houses', '8', 'dwellings', 'A0-Porte 1.2'], doorEntry({ status: 'DONE', by: lea, at: threePm })],
      ]),
    );
    await assertFails(
      updateFields(nationale(), [
        [['houses', '8', 'comeBack'], '2026-11-07'],
        [['houses', '8', 'by'], lea],
        [['houses', '8', 'at'], threePm],
      ]),
    );
  });

  it('should refuse a tournée validated, corrected, or its forgotten house settled', async () => {
    await seed(env, `${roundsPath}/round2`, roundDoc({ housesToMark: 1 }));

    await assertFails(setDoc(doc(phoneOf(env, lea), `${roundsPath}/Ab12`), roundDoc()));
    await assertFails(
      updateDoc(doc(phoneOf(env, lea), `${roundsPath}/round1`), { correctedAt: threePm, free: 3 }),
    );
    await assertFails(
      updateDoc(doc(phoneOf(env, sam), `${roundsPath}/round1`), { correctedAt: threePm, free: 3 }),
    );
    await assertFails(
      updateDoc(doc(phoneOf(env, lea), `${roundsPath}/round2`), {
        housesToMark: increment(-1),
        housesVisited: increment(1),
      }),
    );
  });

  // Each setup change, as the adapters write it on Rue Nationale (or a new
  // street), by [uid]: an active member may no longer make it once the
  // year is ended, an admin with « Rues » in the CS still does.
  const setupChanges = [
    ['add a street', (uid) => setDoc(doc(phoneOf(env, uid), `${streetsPath}/paix`), newStreetDoc())],
    ['add numbers', (uid) => updateFields(nationale(uid), [[['houses', '10'], houseEntry(10)]])],
    ['rename the street', (uid) => updateDoc(nationale(uid), { name: 'Rue Nationale Prolongée' })],
    ['send the street to the Corbeille', (uid) => updateDoc(nationale(uid), { deletedAt: threePm, deletedBy: uid })],
    [
      'remove a number',
      (uid) =>
        updateFields(nationale(uid), [
          [['houses', '4bis', 'deletedAt'], threePm],
          [['houses', '4bis', 'deletedBy'], uid],
        ]),
    ],
    [
      'restore a number',
      (uid) =>
        updateFields(nationale(uid), [
          [['houses', '14', 'deletedAt'], null],
          [['houses', '14', 'deletedBy'], null],
        ]),
    ],
    [
      'renumber a house',
      (uid) =>
        updateFields(nationale(uid), [
          [['houses', '4bis'], deleteField()],
          [['houses', '4ter'], houseEntry(4, { sfx: 'ter', by: uid, at: threePm })],
        ]),
    ],
    [
      'purge a number past its 30 days',
      async (uid) => {
        await seed(env, `${streetsPath}/nationale`, streetDoc({
          houses: { ...streetDoc().houses, 14: houseEntry(14, { deletedAt: at('2026-09-01T08:00:00Z'), deletedBy: lea }) },
        }));
        return updateFields(nationale(uid), [[['houses', '14'], deleteField()]]);
      },
    ],
    [
      'purge a street past its 30 days',
      async (uid) => {
        await seed(env, `${streetsPath}/ancienne`, newStreetDoc({ deletedAt: at('2026-09-01T08:00:00Z'), deletedBy: lea }));
        return deleteDoc(doc(phoneOf(env, uid), `${streetsPath}/ancienne`));
      },
    ],
    ['change its part', (uid) => updateDoc(nationale(uid), { part: { odd: 'none', even: 'all' } })],
    [
      'fill its shape',
      async (uid) => {
        await seed(env, `${streetsPath}/nationale`, streetDoc({ shape: [] }));
        return updateDoc(nationale(uid), { shape: ['eguwGkrx[mQxH'] });
      },
    ],
    [
      'lay a house out as a building',
      (uid) =>
        updateFields(nationale(uid), [
          ...mark('4bis', 'TO_DO', uid),
          [['houses', '4bis', 'labelStyle'], 'FLOOR_AND_NUMBER'],
          [['houses', '4bis', 'layout'], [{ esc: 'A', floor: 0, doors: ['01', '02'] }]],
          [['houses', '4bis', 'dwellings', 'A0-01'], doorEntry()],
          [['houses', '4bis', 'dwellings', 'A0-02'], doorEntry()],
        ]),
    ],
    [
      'turn a building back into a house',
      (uid) =>
        updateFields(nationale(uid), [
          ...mark('8', 'TO_DO', uid),
          [['houses', '8', 'labelStyle'], deleteField()],
          [['houses', '8', 'layout'], deleteField()],
          [['houses', '8', 'dwellings'], deleteField()],
        ]),
    ],
    [
      'say in the shared index the secteur holds the street',
      (uid) =>
        setDoc(
          doc(phoneOf(env, uid), 'streetParts/69264_0420'),
          { sector: 't49', parts: { t49: { number: 49, centreName: 'CS Villefranche', odd: 'all', even: 'all' } } },
          { merge: true },
        ),
    ],
  ];

  for (const [change, run] of setupChanges) {
    it(`should refuse an active member to ${change}`, async () => {
      await assertFails(run(lea));
    });

    it(`should let an admin with « Rues » alone, outside the team, ${change}`, async () => {
      await seed(env, 'admins/rose', adminDoc('Rose', { villefranche: ['streets'] }));

      await assertSucceeds(run('rose'));
    });

    it(`should let a member who is an admin with « Rues » ${change}`, async () => {
      await assertSucceeds(run(manu));
    });

    it(`should still let an active member ${change} once the year is reopened`, async () => {
      await assertSucceeds(reopenYear(sam));

      await assertSucceeds(run(lea));
    });
  }

  it('should refuse an admin without « Rues » the setup', async () => {
    await seed(env, 'admins/camille', adminDoc('Camille', { villefranche: ['campaign', 'sectors', 'teams'] }));

    await assertFails(setupChanges[0][1]('camille'));
    await assertFails(setupChanges[2][1]('camille'));
  });

  it('should accept full writes of the costliest houses from a member admin with « Rues »', async () => {
    // Pins the cost of the dearest path (#70): a member whose year is
    // ended, then the admin's grants read, for houses checked whole.
    const costliest = (n) =>
      buildingEntry({
        n,
        sfx: 'quinquies',
        comeBack: '2026-10-24T18',
        by: manu,
        at: threePm,
        tries: 3,
        deletedAt: threePm,
        deletedBy: manu,
      });
    const houses = {};
    for (let n = 1; n <= 2 * housesPerWrite; n += 1) houses[`${n}quinquies`] = costliest(n);
    const held = {};
    for (let n = 1; n <= 1 + housesPerWrite; n += 1) held[`${n}quinquies`] = costliest(n);
    const part = { odd: [1, 57], even: [2, 30] };

    await assertSucceeds(
      writeInChunks(doc(phoneOf(env, manu), `${streetsPath}/chunked`), newStreetDoc({ houses })),
    );
    await assertSucceeds(
      writeInChunks(doc(phoneOf(env, manu), `${streetsPath}/partly`), newStreetDoc({ houses: held, part })),
    );
  });

  it('should still take the marks and tournées once the year is reopened', async () => {
    await assertSucceeds(reopenYear(manu));

    await assertSucceeds(updateFields(nationale(), mark('4bis', 'DONE')));
    await assertSucceeds(setDoc(doc(phoneOf(env, lea), `${roundsPath}/Ab12`), roundDoc()));
  });
});

describe('the year left, frozen', () => {
  beforeEach(async () => {
    await seed(env, next, nextCampaignDoc());
    await seed(env, `${nextStreets}/nationale`, copyDoc());
    await seed(env, sectorPath, sectorDoc({ currentCampaign: 2027 }));
    await seed(env, `joinCodes/${code}`, previewDoc({ campaign: 2027 }));
  });

  const mark = (uid, path) =>
    updateFields(doc(phoneOf(env, uid), path), [
      [['houses', '4bis', 'status'], 'DONE'],
      [['houses', '4bis', 'comeBack'], null],
      [['houses', '4bis', 'by'], uid],
      [['houses', '4bis', 'at'], threePm],
    ]);

  it('should still take the marks of the current campaign, as the previous app sends them', async () => {
    await assertSucceeds(mark(lea, `${nextStreets}/nationale`));
  });

  it('should refuse a mark in the year left, from a member or an admin', async () => {
    await assertFails(mark(lea, `${streetsPath}/nationale`));
    await assertFails(mark(sam, `${streetsPath}/nationale`));
  });

  it('should refuse a copy written again once the campaign started: it would wipe its marks', async () => {
    const houses = { ...copyDoc().houses, '4bis': houseEntry(4, { sfx: 'bis', status: 'DONE', by: lea, at: threePm }) };
    await seed(env, `${nextStreets}/nationale`, copyDoc({ houses }));

    await assertFails(writeCopies(sam, { nationale: copyDoc() }, { withCampaign: false }));
  });

  it('should refuse a tournée of the year left, validated or corrected', async () => {
    await assertFails(setDoc(doc(phoneOf(env, lea), `${roundsPath}/Ab12`), roundDoc()));
    await assertFails(
      updateDoc(doc(phoneOf(env, lea), `${roundsPath}/round1`), {
        correctedAt: threePm,
        free: 3,
      }),
    );
    await assertFails(
      updateDoc(doc(phoneOf(env, sam), `${roundsPath}/round1`), {
        correctedAt: threePm,
        free: 3,
      }),
    );
  });
});

describe('deleting a past year', () => {
  it('should let an admin delete its streets, its tournées and itself', async () => {
    const db = phoneOf(env, sam);
    const batch = writeBatch(db);
    batch.delete(doc(db, `${streetsPath}/nationale`));
    batch.delete(doc(db, `${roundsPath}/round1`));
    batch.delete(doc(db, `${sectorPath}/campaigns/2026`));

    await assertSucceeds(batch.commit());
  });

  it('should refuse a member who is not an admin', async () => {
    await assertFails(deleteDoc(doc(phoneOf(env, lea), `${roundsPath}/round1`)));
    await assertFails(deleteDoc(doc(phoneOf(env, lea), `${sectorPath}/campaigns/2026`)));
  });
});
