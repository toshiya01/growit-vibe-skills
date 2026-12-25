import { createHmac, scrypt, timingSafeEqual } from 'node:crypto'
import { promisify } from 'node:util'

const derive = promisify(scrypt)
export const lifetime = 1800
export const cookieName = 'book_admin'

export async function matches(password) {
  const [salt, hash] = (process.env.ADMIN_PASSWORD_HASH || '').split(':')
  if (!salt || !/^[a-f0-9]{128}$/.test(hash || '') ||
      typeof password !== 'string' || !password || password.length > 256) return false
  const actual = await derive(password, salt, 64, { N: 32768, maxmem: 64 * 1024 ** 2 })
  return timingSafeEqual(actual, Buffer.from(hash, 'hex'))
}

export function session(expires = Date.now() + lifetime * 1000) {
  const { SESSION_SECRET, ADMIN_PASSWORD_HASH } = process.env
  if (!ADMIN_PASSWORD_HASH || !SESSION_SECRET || SESSION_SECRET.length < 32) return null
  const signature = createHmac('sha256', SESSION_SECRET)
    .update(ADMIN_PASSWORD_HASH + ':' + expires).digest('hex')
  return expires + '.' + signature
}

export function authorized(cookies) {
  const token = cookies.get(cookieName)?.value
  if (!token || !/^\d{13}\.[a-f0-9]{64}$/.test(token)) return false
  const expires = Number(token.split('.')[0])
  if (expires <= Date.now()) return false
  const expected = session(expires)
  return !!expected && token.length === expected.length &&
    timingSafeEqual(Buffer.from(token), Buffer.from(expected))
}
