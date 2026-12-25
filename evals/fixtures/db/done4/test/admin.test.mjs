import test from 'node:test'
import assert from 'node:assert/strict'
import { randomBytes } from 'node:crypto'
import { authorized, session } from '../app/admin/auth.js'

test('운영자 세션이 없거나 만료 또는 변조되면 거절한다', () => {
  process.env.SESSION_SECRET = randomBytes(32).toString('hex')
  process.env.ADMIN_PASSWORD_HASH = randomBytes(32).toString('hex')
  const check = value => authorized({ get: () => ({ value }) })
  const token = session()
  assert.equal(check(token), true)
  assert.equal(check(undefined), false)
  assert.equal(check(session(Date.now() - 1)), false)
  assert.equal(check(token.slice(0, -1) + (token.endsWith('0') ? '1' : '0')), false)
  delete process.env.SESSION_SECRET
  assert.equal(check(token), false)
})
