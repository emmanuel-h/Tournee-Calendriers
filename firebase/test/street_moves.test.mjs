// A street moved across the secteurs of a CS (#178, PLAN §5.22, §8.2):
// FirestoreCentreStreets.move writes it whole in the other secteur, naming
// where it comes from in `movedFrom`, and deletes it from its own, in one
// batch (isStreetMove); or joins it into the same BAN street the other
// secteur holds (isStreetMerge). Only an admin holding « Rues » in the CS
// does it; the index entries follow, as for any street.
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  deleteField,
  doc,
  getDoc,
  setDoc,
  writeBatch,
} from 'firebase/firestore';
import {
  activeMemberDoc,
  adminDoc,
  buildingEntry,
  campaignDoc,
  endedCampaignDoc,
  houseEntry,
  lea,
  manu,
  phoneOf,
  rulesEnvironment,
  sam,
  sectorDoc,
  seed,
  seedTeam,
  streetDoc,
  streetsPath,
  twoPm,
  updateFields,
} from './support.mjs';

let env;

before(async () => {
  env = await rulesEnvironment('demo-street-moves');
});

after(() => env.cleanup());

// Holds « Rues » alone in the CS Villefranche.
const rose = 'rose';
// Holds every permission but « Rues » in the CS Villefranche.
const camille = 'camille';
// Holds « Rues » in the CS Gleizé only.
const gael = 'gael';

const from49 = `${streetsPath}/nationale`;
const streets50 = 'sectors/t50/campaigns/2026/streets';
const streetsGleize = 'sectors/g3/campaigns/2026/streets';
const movedFrom = { sector: 't49', street: 'nationale' };

beforeEach(async () => {
  await env.clearFirestore();
  await seedTeam(env);
  await seed(env, `admins/${rose}`, adminDoc('Rose', { villefranche: ['streets'] }));
  await seed(env, `admins/${camille}`, adminDoc('Camille', { villefranche: ['campaign', 'sectors', 'teams'] }));
  await seed(env, `admins/${gael}`, adminDoc('Gaël', { gleize: ['streets'] }));
  // Secteur 50 of the same CS, Léa active in it too; secteur 3 of Gleizé.
  await seed(env, 'sectors/t50', sectorDoc({ number: 50, joinCode: 'M4N8RT' }));
  await seed(env, 'sectors/t50/members/lea', activeMemberDoc('Léa', manu));
  await seed(env, 'sectors/t50/campaigns/2026', campaignDoc());
  await seed(env, 'rescueCentres/gleize', { name: 'CS Gleizé' });
  await seed(env, 'sectors/g3', sectorDoc({
    number: 3,
    centreKey: 'gleize',
    centreName: 'CS Gleizé',
    joinCode: 'P3Q7ZX',
  }));
  await seed(env, 'sectors/g3/campaigns/2026', campaignDoc());
});

/** Rue Nationale as secteur 49 stores it (streetDoc), moved. */
const movedDoc = (overrides = {}) => ({ ...streetDoc(), movedFrom, ...overrides });

/**
 * [uid] moves Rue Nationale of the 49 to [target] as one batch: [data]
 * set there, the 49's deleted unless [keepSource].
 */
function move(uid, data = movedDoc(), { target = `${streets50}/nationale`, keepSource = false } = {}) {
  const db = phoneOf(env, uid);
  const batch = writeBatch(db).set(doc(db, target), data);
  if (!keepSource) batch.delete(doc(db, from49));
  return batch.commit();
}

/** The document at [path], past the rules. */
async function stored(path) {
  let data;
  await env.withSecurityRulesDisabled(async (context) => {
    data = (await getDoc(doc(context.firestore(), path))).data();
  });
  return data;
}

describe('a street moved to another secteur of the CS', () => {
  it('should be accepted from an admin holding « Rues », its marks '
    + 'included, the source deleted', async () => {
    await assertSucceeds(move(rose));

    const moved = await stored(`${streets50}/nationale`);
    assert(moved.houses['4'].status === 'DONE' && moved.houses['4'].by === lea);
    assert((await stored(from49)) === undefined);
  });

  it('should be accepted from an admin with every permission', async () => {
    await assertSucceeds(move(sam));
  });

  it('should be refused from an admin without « Rues »', async () => {
    await assertFails(move(camille));
  });

  it('should be refused from an admin holding « Rues » in another CS', async () => {
    await assertFails(move(gael));
  });

  it('should be refused from a member of both secteurs', async () => {
    await assertFails(move(lea));
  });

  it('should be refused when the source stays', async () => {
    await assertFails(move(rose, movedDoc(), { keepSource: true }));
  });

  it('should be refused without its source named', async () => {
    await assertFails(move(rose, streetDoc()));
  });

  it('should be refused under another id', async () => {
    await assertFails(move(rose, movedDoc(), { target: `${streets50}/autre` }));
  });

  it('should be refused to a secteur of another CS', async () => {
    await assertFails(move(rose, movedDoc(), { target: `${streetsGleize}/nationale` }));
    await assertFails(move(sam, movedDoc(), { target: `${streetsGleize}/nationale` }));
  });

  it('should be refused into the secteur it comes from', async () => {
    const db = phoneOf(env, rose);
    await assertFails(setDoc(doc(db, from49), {
      ...streetDoc(),
      movedFrom: { sector: 't49', street: 'nationale' },
    }));
  });

  for (const [what, overrides] of [
    ['a new name', { name: 'Rue Nationale Prolongée' }],
    ['another commune', { communeCode: '69092', communeName: 'Gleizé' }],
    ['another BAN street', { banId: '69264_0001' }],
    ['a part the source does not hold', { part: { odd: 'all', even: 'none' } }],
    ['a number the source does not have', {
      houses: { ...streetDoc().houses, 99: houseEntry(99) },
    }],
    ['a field of no street', { note: 'chien' }],
    ['a source naming more than the secteur and the street', {
      movedFrom: { ...movedFrom, campaign: 2026 },
    }],
    ['in the Corbeille', { deletedAt: twoPm, deletedBy: rose }],
  ]) {
    it(`should be refused with ${what}`, async () => {
      await assertFails(move(rose, movedDoc(overrides)));
    });
  }

  it('should be accepted with fewer numbers than the source', async () => {
    const { houses } = streetDoc();
    delete houses['14ter'];
    await assertSucceeds(move(rose, movedDoc({ houses })));
  });

  it('should keep the part the source holds', async () => {
    const part = { odd: 'none', even: [2, 30] };
    await seed(env, from49, streetDoc({ part }));
    await assertSucceeds(move(rose, movedDoc({ part })));
  });

  it('should be refused from a source in the Corbeille', async () => {
    await seed(env, from49, streetDoc({ deletedAt: twoPm, deletedBy: lea }));
    await assertFails(move(rose, movedDoc({ deletedAt: null, deletedBy: null })));
  });

  it('should be refused from a secteur working on another year', async () => {
    await seed(env, 'sectors/t50', sectorDoc({ number: 50, joinCode: 'M4N8RT', currentCampaign: 2027 }));
    await seed(env, 'sectors/t50/campaigns/2027', campaignDoc());
    await assertFails(move(rose, movedDoc(), {
      target: 'sectors/t50/campaigns/2027/streets/nationale',
    }));
  });

  it('should be accepted once the year is ended', async () => {
    await seed(env, 'sectors/t49/campaigns/2026', endedCampaignDoc(manu));
    await seed(env, 'sectors/t50/campaigns/2026', endedCampaignDoc(manu));
    await assertSucceeds(move(rose));
  });

  it('should fit a street of 300 numbers and buildings in one write', async () => {
    const houses = {};
    for (let n = 1; n <= 300; n++) {
      houses[n] = n % 10 === 0
        ? buildingEntry({ n, labelStyle: 'FLOOR_AND_NUMBER' })
        : houseEntry(n, { status: 'DONE', by: lea, at: twoPm, calendars: 2 });
    }
    await seed(env, from49, streetDoc({ houses }));
    await assertSucceeds(move(rose, movedDoc({ houses })));
  });
});

describe('a street joined into the same street of the other secteur', () => {
  const held = `${streets50}/nationale50`;

  beforeEach(async () => {
    // The 50 holds the even side of Rue Nationale, 2 to 30, with a 2 done.
    await seed(env, held, streetDoc({
      part: { odd: 'none', even: [2, 30] },
      houses: {
        2: houseEntry(2, { status: 'DONE', by: 'paul', at: twoPm }),
      },
    }));
  });

  /** The 50's street once the 49's is joined into it (Street.absorb). */
  const joinedDoc = (overrides = {}) => ({
    ...streetDoc(),
    houses: {
      ...streetDoc().houses,
      2: houseEntry(2, { status: 'DONE', by: 'paul', at: twoPm }),
    },
    movedFrom,
    ...overrides,
  });

  it('should be accepted from an admin holding « Rues », the source '
    + 'deleted', async () => {
    await assertSucceeds(move(rose, joinedDoc(), { target: held }));
    assert((await stored(from49)) === undefined);
  });

  it('should be accepted with the street brought out of the Corbeille', async () => {
    await seed(env, held, streetDoc({ deletedAt: twoPm, deletedBy: lea, houses: {} }));
    await assertSucceeds(move(rose, movedDoc(), { target: held }));
  });

  it('should be accepted holding the two parts as one', async () => {
    await seed(env, from49, streetDoc({ part: { odd: 'none', even: [4, 14] } }));
    await assertSucceeds(move(rose, joinedDoc({ part: { odd: 'none', even: [2, 30] } }), { target: held }));
  });

  it('should be refused from a member', async () => {
    await assertFails(move(lea, joinedDoc(), { target: held }));
  });

  it('should be refused when the source stays', async () => {
    await assertFails(move(rose, joinedDoc(), { target: held, keepSource: true }));
  });

  for (const [what, overrides] of [
    ['a new name', { name: 'Rue Nationale Prolongée' }],
    ['another shape', { shape: [] }],
    ['a number neither has', {
      houses: { ...joinedDoc().houses, 99: houseEntry(99) },
    }],
    ['a part that is no part', { part: { odd: 'some' } }],
    ['left in the Corbeille', { deletedAt: twoPm, deletedBy: rose }],
  ]) {
    it(`should be refused with ${what}`, async () => {
      await assertFails(move(rose, joinedDoc(overrides), { target: held }));
    });
  }

  it('should be refused into another BAN street', async () => {
    await seed(env, held, streetDoc({ banId: '69264_0001' }));
    await assertFails(move(rose, joinedDoc({ banId: '69264_0001' }), { target: held }));
  });

  it('should be refused into a street typed by hand', async () => {
    await seed(env, held, streetDoc({ banId: null }));
    await assertFails(move(rose, joinedDoc({ banId: null }), { target: held }));
  });
});

describe('a street that was moved', () => {
  beforeEach(async () => {
    await assertSucceeds(move(rose));
  });

  it('should take the marks of the members of its new secteur', async () => {
    const ref = doc(phoneOf(env, lea), `${streets50}/nationale`);
    await assertSucceeds(updateFields(ref, [
      [['houses', '4', 'status'], 'NOBODY_HOME'],
      [['houses', '4', 'comeBack'], null],
      [['houses', '4', 'tries'], 1],
      [['houses', '4', 'by'], lea],
      [['houses', '4', 'at'], twoPm],
    ]));
  });

  it('should never be written again as a move from its old place', async () => {
    await assertFails(setDoc(
      doc(phoneOf(env, rose), `${streets50}/nationale`),
      movedDoc({
        houses: {
          ...streetDoc().houses,
          4: houseEntry(4, { status: 'REFUSED', by: 'paul', at: twoPm }),
          6: houseEntry(6, { status: 'DONE', by: 'paul', at: twoPm }),
        },
      }),
    ));
  });
});

describe('the index entries of a move', () => {
  const partsPath = 'streetParts/69264_0420';

  it('should be moved by an admin holding « Rues »', async () => {
    await seed(env, partsPath, {
      sector: 't49',
      parts: { t49: { number: 49, centreName: 'CS Villefranche', odd: 'all', even: 'all' } },
    });
    const db = phoneOf(env, rose);
    await assertSucceeds(setDoc(doc(db, partsPath), {
      sector: 't50',
      parts: { t50: { number: 50, centreName: 'CS Villefranche', odd: 'all', even: 'all' } },
    }, { merge: true }));
    await assertSucceeds(setDoc(doc(db, partsPath), {
      sector: 't49',
      parts: { t49: deleteField() },
    }, { merge: true }));
  });
});

/** Fails the test unless [condition] holds. */
function assert(condition) {
  if (!condition) throw new Error('assertion failed');
}
