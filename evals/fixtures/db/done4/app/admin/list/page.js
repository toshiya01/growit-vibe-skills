import { redirect } from 'next/navigation'
import { roster } from '../roster'

export default async function List() {
  const { status, rows } = await roster()
  if (status === 401) redirect('/admin')
  return (
    <main className="admin">
      <header>한 장 더
        <form action="/admin/session" method="post">
          <button name="action" value="logout">로그아웃</button>
        </form>
      </header>
      <section>
        <h1>신청자 명단</h1>
        {!rows ? <p role="alert">명단을 불러오지 못했어요. 새로고침해 주세요.</p> :
          <>
            <p>{rows.length ? '총 ' + rows.length + '명' : '아직 신청자가 없어요.'}</p>
            <ol>{rows.map(({ nickname }, index) => <li key={index}>{nickname}</li>)}</ol>
          </>}
      </section>
    </main>
  )
}
