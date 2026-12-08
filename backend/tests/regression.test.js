const request = require('supertest');
const mongoose = require('mongoose');
const app = require('../src/app');
const { Category } = require('../src/models/Category');
const Transaction = require('../src/models/Transaction');

const ownerUid = 'test-reg-owner';
const otherUid = 'test-reg-other';
const ownerToken = `Bearer test-token-${ownerUid}`;

let expenseCat;
let incomeCat;
let txId;

beforeAll(async () => {
  const mongoUri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/personal_expense_tracker_test';
  await mongoose.connect(mongoUri);
  await Category.deleteMany({ firebaseUid: { $in: [ownerUid, otherUid] } });
  await Transaction.deleteMany({ firebaseUid: { $in: [ownerUid, otherUid] } });

  expenseCat = await Category.create({ firebaseUid: ownerUid, name: 'Reg Food', type: 'expense', color: '#EF4444' });
  incomeCat = await Category.create({ firebaseUid: ownerUid, name: 'Reg Salary', type: 'income', color: '#10B981' });

  const res = await request(app)
    .post('/api/v1/transactions')
    .set('Authorization', ownerToken)
    .send({ type: 'expense', amountMinor: 500, categoryId: expenseCat._id.toString(), description: 'Lunch (team)' });
  txId = res.body.data._id;
});

afterAll(async () => {
  await Category.deleteMany({ firebaseUid: { $in: [ownerUid, otherUid] } });
  await Transaction.deleteMany({ firebaseUid: { $in: [ownerUid, otherUid] } });
  await mongoose.disconnect();
});

describe('Error responses carry the right HTTP status', () => {
  it('returns 404 (not 200) when the category does not exist', async () => {
    const res = await request(app)
      .post('/api/v1/transactions')
      .set('Authorization', ownerToken)
      .send({ type: 'expense', amountMinor: 100, categoryId: new mongoose.Types.ObjectId().toString(), description: 'x' });
    expect(res.status).toBe(404);
    expect(res.body.success).toBe(false);
  });

  it('returns 409 for a duplicate category name', async () => {
    const res = await request(app)
      .post('/api/v1/categories')
      .set('Authorization', ownerToken)
      .send({ name: 'reg food', type: 'expense', color: '#EF4444', icon: 'restaurant' });
    expect(res.status).toBe(409);
  });
});

describe('Transaction updates cannot change ownership', () => {
  it('ignores firebaseUid in the request body', async () => {
    const res = await request(app)
      .put(`/api/v1/transactions/${txId}`)
      .set('Authorization', ownerToken)
      .send({ firebaseUid: otherUid, note: 'edited' });
    expect(res.status).toBe(200);

    const stored = await Transaction.findById(txId).lean();
    expect(stored.firebaseUid).toBe(ownerUid);
    expect(stored.note).toBe('edited');
    expect(await Transaction.countDocuments({ firebaseUid: otherUid })).toBe(0);
  });

  it('rejects changing the type without a matching category', async () => {
    const res = await request(app)
      .put(`/api/v1/transactions/${txId}`)
      .set('Authorization', ownerToken)
      .send({ type: 'income' });
    expect(res.status).toBe(400);
  });

  it('allows changing the type together with a matching category', async () => {
    const res = await request(app)
      .put(`/api/v1/transactions/${txId}`)
      .set('Authorization', ownerToken)
      .send({ type: 'income', categoryId: incomeCat._id.toString() });
    expect(res.status).toBe(200);
    expect(res.body.data.type).toBe('income');
  });
});

describe('Special characters are treated as plain text', () => {
  it('searches for "(" without a server error', async () => {
    const res = await request(app)
      .get('/api/v1/transactions')
      .query({ search: '(' })
      .set('Authorization', ownerToken);
    expect(res.status).toBe(200);
    expect(res.body.data.length).toBe(1);
  });

  it('creates a category named "C++" and blocks a duplicate of it', async () => {
    const body = { name: 'C++', type: 'expense', color: '#EF4444', icon: 'code' };
    const first = await request(app).post('/api/v1/categories').set('Authorization', ownerToken).send(body);
    expect(first.status).toBe(201);
    const second = await request(app).post('/api/v1/categories').set('Authorization', ownerToken).send(body);
    expect(second.status).toBe(409);
  });
});

describe('uploaded avatars', () => {
  const fs = require('fs');
  const path = require('path');
  const dir = path.join(__dirname, '../uploads/avatars');
  const file = path.join(dir, 'cors-test.png');

  beforeAll(() => {
    fs.mkdirSync(dir, { recursive: true });
    fs.writeFileSync(file, Buffer.from([137, 80, 78, 71]));
  });
  afterAll(() => fs.rmSync(file, { force: true }));

  it('are readable from another website (needed to show them in the web app)', async () => {
    const res = await request(app)
      .get('/uploads/avatars/cors-test.png')
      .set('Origin', 'https://some-site.example');

    expect(res.status).toBe(200);
    expect(res.headers['access-control-allow-origin']).toBe('*');
  });
});
