// Seeds the Firebase Emulator Suite with the sample data in
// assets/demo/demo_data.json (the same file demo mode uses).
//
//   firebase emulators:start            (in the project root, separate terminal)
//   cd tool/seed && npm install && npm run seed
//
// Safe to run repeatedly: documents and users are upserted with fixed IDs.
// Refuses to run against anything but the emulators.

process.env.FIRESTORE_EMULATOR_HOST ??= '127.0.0.1:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= '127.0.0.1:9099';

import { readFileSync } from 'node:fs';
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

const PROJECT_ID = 'demo-barberapp';
if (!PROJECT_ID.startsWith('demo-')) {
  throw new Error('Seed script only runs against a demo- (emulator) project.');
}

const data = JSON.parse(
  readFileSync(new URL('../../assets/demo/demo_data.json', import.meta.url), 'utf8'),
);

initializeApp({ projectId: PROJECT_ID });
const auth = getAuth();
const db = getFirestore();

async function upsertAuthUser({ uid, email, password, name }) {
  const props = { email, password, displayName: name, emailVerified: true };
  try {
    await auth.updateUser(uid, props);
  } catch (e) {
    if (e.code !== 'auth/user-not-found') throw e;
    await auth.createUser({ uid, ...props });
  }
}

async function main() {
  const batch = db.batch();

  batch.set(db.doc('settings/app'), data.settings);

  const priceOf = {};
  data.services.forEach(({ id, ...s }, i) => {
    priceOf[id] = s.priceCents;
    batch.set(db.doc(`services/${id}`), { ...s, active: true, sortOrder: i });
  });

  data.barbers.forEach(({ id, schedule, ...b }, i) => {
    batch.set(db.doc(`barbers/${id}`), {
      ...b,
      photoUrl: null,
      active: true,
      sortOrder: i,
      workingHours: data.schedules[schedule],
      startingPriceCents: Math.min(...b.serviceIds.map((s) => priceOf[s])),
    });
  });

  for (const u of data.users) {
    if (u.password) await upsertAuthUser(u);
    batch.set(db.doc(`users/${u.uid}`), {
      name: u.name,
      email: u.email,
      role: u.role,
      barberId: u.barberId ?? null,
      phone: u.phone ?? null,
      photoUrl: null,
      completedCuts: u.completedCuts ?? 0,
      favoriteBarberIds: u.favoriteBarberIds ?? [],
      createdAt: FieldValue.serverTimestamp(),
    });
  }

  for (const inv of data.barberInvites) {
    batch.set(db.doc(`barberInvites/${inv.email}`), {
      ...inv,
      createdAt: FieldValue.serverTimestamp(),
    });
  }

  const bookingCount = seedSampleBookings(batch);
  for (const v of (data.vouchers ?? []).filter((x) => x.code)) {
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + v.expiresInDays);
    const createdAt = new Date();
    createdAt.setDate(createdAt.getDate() - 3);
    batch.set(db.doc(`vouchers/${v.code}`), {
      clientId: v.clientUid, code: v.code, percent: v.percent, source: v.source,
      status: v.status, note: v.note ?? null, expiresAt, createdAt,
    });
  }
  await batch.commit();

  console.log('Seed complete:');
  console.log(`  ${bookingCount} sample bookings (relative to today)`);
  console.log(`  ${data.services.length} services, ${data.barbers.length} barbers, ${data.users.length} users`);
  for (const u of data.users.filter((u) => u.password)) {
    console.log(`  ${u.role.padEnd(6)} ${u.email} / ${u.password}`);
  }
}

// Mirrors _seedSampleBookings in lib/demo/demo_backend.dart.
function seedSampleBookings(batch) {
  const STEP = 15;
  const pad = (n, w = 2) => String(n).padStart(w, '0');
  const dateKey = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
  const isoWeekday = (d) => ((d.getDay() + 6) % 7) + 1;
  const services = Object.fromEntries(data.services.map((s) => [s.id, s]));
  const barbers = Object.fromEntries(data.barbers.map((b) => [b.id, b]));
  const users = Object.fromEntries(data.users.map((u) => [u.uid, u]));
  const works = (b, d) =>
    data.schedules[b.schedule][String(isoWeekday(d))]?.open === true &&
    !b.daysOff.includes(dateKey(d));

  const today = new Date();
  today.setHours(0, 0, 0, 0);
  let n = 0;
  for (const sample of data.sampleBookings.filter((x) => x.barberId)) {
    n++;
    const barber = barbers[sample.barberId];
    const service = services[sample.serviceId];
    const client = users[sample.clientUid];
    const date = new Date(today);
    date.setDate(date.getDate() + sample.dayOffset);
    for (let i = 0; i < 14 && !works(barber, date); i++) {
      date.setDate(date.getDate() + (sample.dayOffset < 0 ? -1 : 1));
    }
    const [h, m] = sample.time.split(':').map(Number);
    const start = h * 60 + m;
    const duration = service.durationMinutes;
    const startAt = new Date(date);
    startAt.setMinutes(start);
    const endAt = new Date(startAt.getTime() + duration * 60000);
    const status = sample.status ?? 'confirmed';
    const blocks = Math.ceil(duration / STEP);
    const lockIds = [];
    for (let b = 0; b < blocks; b++) {
      const min = start + b * STEP;
      lockIds.push(`${dateKey(date).replaceAll('-', '')}_${pad(Math.floor(min / 60))}${pad(min % 60)}`);
    }
    const bookingId = `sample-booking-${n}`;
    const orderId = `sample-order-${n}`;
    const code = `BA-DEMO${pad(n)}`;

    if (status === 'confirmed') {
      lockIds.forEach((id, b) =>
        batch.set(db.doc(`barbers/${barber.id}/slotLocks/${id}`), {
          bookingId, clientId: client.uid, date: dateKey(date), minute: start + b * STEP,
        }),
      );
    }
    const line = {
      serviceId: service.id, serviceName: service.name,
      barberId: barber.id, barberName: barber.name,
      startAt, endAt, priceCents: service.priceCents, durationMinutes: duration,
    };
    const paymentStatus = status === 'completed' ? 'paid' : 'unpaid';
    batch.set(db.doc(`bookings/${bookingId}`), {
      ...line, orderId, code,
      clientId: client.uid, clientName: client.name, clientPhone: client.phone ?? null,
      dateKey: dateKey(date), lockIds, status,
      paymentMethod: 'cash_at_shop', paymentStatus,
      createdAt: FieldValue.serverTimestamp(),
    });
    batch.set(db.doc(`orders/${orderId}`), {
      code, clientId: client.uid, clientName: client.name, status,
      paymentMethod: 'cash_at_shop', paymentStatus,
      subtotalCents: service.priceCents, discountCents: 0, totalCents: service.priceCents,
      totalMinutes: duration, items: [{ bookingId, ...line }],
      createdAt: FieldValue.serverTimestamp(),
    });
  }
  return n;
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
