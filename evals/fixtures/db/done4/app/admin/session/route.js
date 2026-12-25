import { NextResponse } from 'next/server'
import { cookieName, lifetime, matches, session } from '../auth'

let attempts = 0
let resetAt = 0

export async function POST(request) {
  const origin = request.headers.get('origin')
  if (!['https://', 'http://'].some(protocol => origin === protocol + request.headers.get('host')) ||
      !request.headers.get('content-type')?.startsWith('application/x-www-form-urlencoded')) {
    return new Response(null, { status: 403 })
  }

  const form = await request.formData()
  let token = null
  let destination = '/admin'
  if (form.get('action') === 'login') {
    if (Date.now() >= resetAt) {
      attempts = 0
      resetAt = Date.now() + 60000
    }
    if (++attempts > 8) destination = '/admin?error=limit'
    else {
      if (await matches(form.get('password'))) token = session()
      destination = token ? '/admin/list' : '/admin?error=password'
    }
  }
  const response = new NextResponse(null, { status: 303, headers: {
    Location: destination, 'Cache-Control': 'no-store',
  } })
  response.cookies.set(cookieName, token || '', {
    httpOnly: true, sameSite: 'strict', path: '/',
    secure: !!process.env.VERCEL || origin.startsWith('https://'),
    maxAge: token ? lifetime : 0,
  })
  return response
}
