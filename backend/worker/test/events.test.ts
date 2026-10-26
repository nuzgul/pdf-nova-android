// node --test test/events.test.ts — anonymous usage counters.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { handleEvents } from '../src/events.ts';

const post = (body: unknown) => new Request('https://api.test/v1/events', { method: 'POST', body: typeof body === 'string' ? body : JSON.stringify(body) });

test('records one data point per counter: event, tool, version, count', async () => {
  const points: unknown[] = [];
  const env = { EVENTS: { writeDataPoint: (p: unknown) => void points.push(p) } };
  const res = await handleEvents(post({ v: '1.0.0+4', c: { appOpen: 1, 'exportCompleted:merge': 2 } }), env);
  assert.equal(res.status, 204);
  assert.deepEqual(points, [
    { blobs: ['appOpen', '', '1.0.0+4'], doubles: [1], indexes: ['appOpen'] },
    { blobs: ['exportCompleted', 'merge', '1.0.0+4'], doubles: [2], indexes: ['exportCompleted'] },
  ]);
});

test('refuses anything that is not a short name -> small count map, and records nothing', async () => {
  const points: unknown[] = [];
  const env = { EVENTS: { writeDataPoint: (p: unknown) => void points.push(p) } };
  for (const bad of [
    'not json',
    { c: { appOpen: 1 } }, // no version
    { v: '1.0', c: [1] },
    { v: '1.0', c: { 'my file.pdf': 1 } }, // free text never gets in
    { v: '1.0', c: { appOpen: 0 } },
    { v: '1.0', c: { appOpen: 1.5 } },
    { v: '1.0', c: { appOpen: 5000 } },
    { v: '1.0', c: Object.fromEntries(Array.from({ length: 61 }, (_, i) => ['a'.repeat(1 + (i % 30)) + 'b'.repeat(1 + Math.floor(i / 30)), 1])) },
  ]) {
    assert.equal((await handleEvents(post(bad), env)).status, 400, JSON.stringify(bad));
  }
  assert.equal((await handleEvents(post('x'.repeat(9000)), env)).status, 413);
  assert.equal(points.length, 0);
});

test('without the binding the call still succeeds (nothing kept)', async () => {
  assert.equal((await handleEvents(post({ v: '1.0', c: { appOpen: 1 } }), {})).status, 204);
});
