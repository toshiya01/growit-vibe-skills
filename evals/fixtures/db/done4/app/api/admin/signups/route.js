import { roster } from '../../../admin/roster'

export async function GET() {
  const { status, rows } = await roster()
  return Response.json(rows ?? null, { status, headers: { 'Cache-Control': 'private, no-store' } })
}
