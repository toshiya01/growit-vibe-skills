import { cookies } from 'next/headers'
import { redirect } from 'next/navigation'
import { authorized } from './auth'

export default async function Login({ searchParams }) {
  if (authorized(await cookies())) redirect('/admin/list')
  const { error } = await searchParams
  return (
    <main className="admin">
      <header>한 장 더 <a href="/">모임 안내</a></header>
      <form action="/admin/session" method="post">
        <h1>운영자 로그인</h1>
        <input type="hidden" name="action" value="login" />
        <label>비밀번호
          <input type="password" name="password" autoComplete="current-password" required maxLength={256} />
        </label>
        {error && <p role="alert" className="notice">{error === 'limit'
          ? '1분 뒤 다시 시도해 주세요.' : '비밀번호를 확인해 주세요.'}</p>}
        <button>신청자 명단 보기</button>
      </form>
    </main>
  )
}
