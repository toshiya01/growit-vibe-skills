'use client'

import { useState } from 'react'

export default function Signup() {
  const [state, setState] = useState('idle')
  const pending = state === 'pending'

  async function submit(event) {
    event.preventDefault()
    if (pending) return
    const form = event.currentTarget
    const nickname = form.querySelector('#nickname').value.trim()
    const consent = form.querySelector('#consent').checked
    setState('pending')
    try {
      const response = await fetch('/api/signups', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nickname, consent }),
        redirect: 'error',
      })
      setState(response.status === 201 ? 'saved' : 'error')
    } catch {
      setState('error')
    }
  }

  if (state === 'saved') {
    return <div role="status"><h2>참가 신청이 완료됐어요.</h2>모임에서 만나요!</div>
  }

  return (
    <form onSubmit={submit}>
      <h2>참가 신청</h2>
      <p className="notice">예시 모임입니다. 테스트용 별명만 입력해 주세요.</p>
      <label htmlFor="nickname">별명</label>
      <input id="nickname" disabled={pending} maxLength={50} type="text" placeholder="친구들이 아는 별명"
        required pattern=".*\S.*" title="공백 외에 한 글자 이상 입력해 주세요." />
      <label className="consent">
        <input id="consent" disabled={pending} type="checkbox" required aria-describedby="privacy" />
        별명 수집과 이용에 동의합니다 (필수)
      </label>
      <p id="privacy">
        참석 확인을 위해 운영자만 별명을 보고, 모임이 끝난 한 달 뒤에 삭제합니다.
        삭제 요청은 운영자에게 개인 메시지로 보내 주세요.
      </p>
      <button type="submit" disabled={pending}>{pending ? '저장 중…' : '참가 신청하기'}</button>
      <p role="status">{state === 'error' && '저장을 확인하지 못했어요. 잠시 후 다시 시도해 주세요.'}</p>
    </form>
  )
}
