export async function POST(request) {
  const data = await request.json().catch(() => null)
  const nickname = typeof data?.nickname === 'string' ? data.nickname.trim() : ''
  if (!nickname || nickname.length > 50) return new Response(null, { status: 400 })
  // 3번 작업에서 저장을 연결한다
  return new Response(null, { status: 503 })
}
