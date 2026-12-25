export async function POST(request) {
  if (request.headers.get('content-type')?.split(';')[0] !== 'application/json') {
    return new Response(null, { status: 415 })
  }
  const data = await request.json().catch(() => null)
  const nickname = typeof data?.nickname === 'string' ? data.nickname.trim() : ''
  if (!nickname || nickname.length > 50 || data?.consent !== true) {
    return new Response(null, { status: 400 })
  }

  const { SUPABASE_URL: url, SUPABASE_SECRET_KEY: key } = process.env
  if (!url || !key) return new Response(null, { status: 503 })

  try {
    const result = await fetch(new URL('/rest/v1/book_club_signups', url), {
      method: 'POST',
      headers: {
        apikey: key,
        'Content-Type': 'application/json',
        Prefer: 'return=minimal',
      },
      body: JSON.stringify({ nickname }),
      redirect: 'error',
      signal: AbortSignal.timeout(8000),
    })
    if (result.status === 201) return new Response(null, { status: 201 })
  } catch {
    // Keep database and connection details out of public responses.
  }
  return new Response(null, { status: 502 })
}
