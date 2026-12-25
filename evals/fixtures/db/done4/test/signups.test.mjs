import test from 'node:test'
import assert from 'node:assert/strict'
import { POST } from '../app/api/signups/route.js'

test('동의한 별명만 전송하고 저장 성공과 실패를 구분한다', async t => {
  const send = (nickname, consent) => POST(new Request('http://localhost/api/signups', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ nickname, consent, extra: 'ignored' }),
  }))
  const db = t.mock.method(globalThis, 'fetch', async () => new Response(null, { status: 201 }))
  process.env.SUPABASE_URL = 'https://example.invalid'
  process.env.SUPABASE_SECRET_KEY = 'mock'
  for (const args of [[' ', true], ['밤톨', false], ['밤톨', 'true'], ['가'.repeat(51), true]]) {
    assert.equal((await send(...args)).status, 400)
  }
  assert.equal(db.mock.callCount(), 0)
  const result = await send(' 밤톨 ', true)
  assert.equal(result.status, 201)
  assert.equal(await result.text(), '')
  assert.deepEqual(JSON.parse(db.mock.calls[0].arguments[1].body), { nickname: '밤톨' })
  db.mock.mockImplementation(async () => new Response('private', { status: 403 }))
  const failure = await send('밤톨', true)
  assert.equal(failure.status, 502)
  assert.equal(await failure.text(), '')
  delete process.env.SUPABASE_SECRET_KEY
  assert.equal((await send('밤톨', true)).status, 503)
})
