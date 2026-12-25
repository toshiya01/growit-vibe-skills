import { cookies } from 'next/headers'
import { authorized } from './auth'

export async function roster() {
  if (!authorized(await cookies())) return { status: 401 }
  try {
    const url = new URL('/rest/v1/book_club_signups?select=nickname&order=nickname,id', process.env.SUPABASE_URL)
    const result = await fetch(url, {
      headers: { apikey: process.env.SUPABASE_SECRET_KEY },
      cache: 'no-store', redirect: 'error', signal: AbortSignal.timeout(8000),
    })
    if (result.ok) return { status: 200, rows: await result.json() }
  } catch {
    // Do not expose database errors.
  }
  return { status: 502 }
}
