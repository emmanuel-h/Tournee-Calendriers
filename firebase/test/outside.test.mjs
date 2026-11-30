// « Hors CS » (#177, PLAN §5.22, §6.2 `rescueCentres/{centreKey}/outside/
// {banId}`, §8.2): FirestoreOutsideStreets sets a BAN street aside for a
// CS in a transaction (read, then create), deletes it on « Rétablir », and
// lists them with the Couverture; only an admin holding « Rues » in that
// CS does any of it.
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  runTransaction,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';
import {
  adminDoc,
  at,
  lea,
  phoneOf,
  rulesEnvironment,
  sam,
  seed,
  seedTeam,
  zoe,
} from './support.mjs';

let env;

before(async () => {
  env = await rulesEnvironment('demo-outside');
});

after(() => env.cleanup());

const outsidePath = 'rescueCentres/villefranche/outside';
const pasteurPath = `${outsidePath}/69264_0100`;
// Holds « Rues » in the CS Gleizé only.
const gael = 'gael';
// The super admin, with the global permissions and no CS grant.
const superOnly = 'superOnly';
// An admin with every permission in the CS but « Rues ».
const camille = 'camille';

/** The document FirestoreOutsideStreets writes for [uid]. */
const outsideDoc = (uid, overrides = {}) => ({
  name: 'Rue Pasteur',
  commune: 'Villefranche-sur-Saône',
  setBy: uid,
  setAt: serverTimestamp(),
  ...overrides,
});

beforeEach(async () => {
  await env.clearFirestore();
  await seedTeam(env);
  await seed(env, `admins/${gael}`, adminDoc('Gaël', { gleize: ['streets'] }));
  await seed(env, `admins/${superOnly}`, { global: ['admins', 'centres'] });
  await seed(env, `admins/${camille}`, adminDoc('Camille', { villefranche: ['campaign', 'sectors', 'teams'] }));
  await seed(env, 'rescueCentres/gleize', { name: 'CS Gleizé' });
  await seed(env, `${outsidePath}/69264_0200`, {
    name: 'Rue Gambetta',
    commune: 'Villefranche-sur-Saône',
    setBy: sam,
    setAt: at('2026-12-12T09:00:00Z'),
  });
});

describe('setting a street aside', () => {
  it('should let an admin with « Rues » in the CS set one aside, as the '
    + 'adapter\'s transaction does', async () => {
    const db = phoneOf(env, sam);
    await assertSucceeds(runTransaction(db, async (transaction) => {
      const ref = doc(db, pasteurPath);
      await transaction.get(ref);
      transaction.set(ref, outsideDoc(sam));
    }));
  });

  it('should refuse it in another CS', async () => {
    await assertFails(setDoc(
      doc(phoneOf(env, sam), 'rescueCentres/gleize/outside/69092_0100'),
      outsideDoc(sam),
    ));
  });

  it('should refuse it to an admin with « Rues » in another CS', async () => {
    await assertFails(setDoc(doc(phoneOf(env, gael), pasteurPath), outsideDoc(gael)));
  });

  it('should refuse it to a member, to a stranger, to the super admin '
    + 'and to an admin without « Rues »', async () => {
    for (const uid of [lea, zoe, superOnly, camille]) {
      await assertFails(setDoc(doc(phoneOf(env, uid), pasteurPath), outsideDoc(uid)));
    }
  });

  it('should refuse it in someone else\'s name', async () => {
    await assertFails(setDoc(doc(phoneOf(env, sam), pasteurPath), outsideDoc(lea)));
  });

  it('should refuse a time of the phone', async () => {
    await assertFails(setDoc(
      doc(phoneOf(env, sam), pasteurPath),
      outsideDoc(sam, { setAt: at('2026-12-12T09:00:00Z') }),
    ));
  });

  it('should refuse a field more, or one missing', async () => {
    const db = phoneOf(env, sam);
    await assertFails(setDoc(doc(db, pasteurPath), outsideDoc(sam, { note: 'personne' })));
    const { commune, ...withoutCommune } = outsideDoc(sam);
    await assertFails(setDoc(doc(db, pasteurPath), withoutCommune));
  });

  it('should refuse a name or a commune the app does not write', async () => {
    const db = phoneOf(env, sam);
    for (const overrides of [
      { name: '' },
      { name: ' Rue Pasteur' },
      { name: 'Rue  Pasteur' },
      { name: 'R'.repeat(151) },
      { name: 12 },
      { commune: '' },
      { commune: 'Villefranche ' },
      { commune: 'V'.repeat(151) },
    ]) {
      await assertFails(setDoc(doc(db, pasteurPath), outsideDoc(sam, overrides)));
    }
    await assertSucceeds(setDoc(doc(db, pasteurPath), outsideDoc(sam, { name: 'R'.repeat(150) })));
  });

  it('should refuse an id longer than a BAN id may be', async () => {
    await assertFails(setDoc(
      doc(phoneOf(env, sam), `${outsidePath}/${'6'.repeat(101)}`),
      outsideDoc(sam),
    ));
    await assertSucceeds(setDoc(
      doc(phoneOf(env, sam), `${outsidePath}/${'6'.repeat(100)}`),
      outsideDoc(sam),
    ));
  });

  it('should refuse any change of a street set aside', async () => {
    await assertFails(updateDoc(
      doc(phoneOf(env, sam), `${outsidePath}/69264_0200`),
      { setBy: sam, setAt: serverTimestamp(), name: 'Rue Gambetta Prolongée' },
    ));
  });
});

describe('reading and restoring', () => {
  it('should let an admin with « Rues » in the CS list them and read one', async () => {
    const db = phoneOf(env, sam);
    await assertSucceeds(getDocs(collection(db, outsidePath)));
    await assertSucceeds(getDoc(doc(db, pasteurPath)));
  });

  it('should refuse the list to anyone else', async () => {
    for (const uid of [gael, lea, zoe, superOnly, camille]) {
      await assertFails(getDocs(collection(phoneOf(env, uid), outsidePath)));
    }
  });

  it('should let an admin with « Rues » in the CS restore one', async () => {
    await assertSucceeds(deleteDoc(doc(phoneOf(env, sam), `${outsidePath}/69264_0200`)));
  });

  it('should refuse « Rétablir » to anyone else', async () => {
    for (const uid of [gael, lea, zoe, superOnly, camille]) {
      await assertFails(deleteDoc(doc(phoneOf(env, uid), `${outsidePath}/69264_0200`)));
    }
  });
});
