import Signup from "./signup"

export default function Home() {
  return (
    <main>
      <header>한 장 더 <span>독서 모임 · BOOK CLUB</span></header>
      <div className="spread">
        <section>
          <svg viewBox="0 0 400 260" aria-hidden="true">
            <clipPath id="window">
              <path d="M50 211V161a150 150 0 0 1 300 0v50Z"/>
            </clipPath>
            <g clipPath="url(#window)">
              <rect width="400" height="220" fill="#f6dfb6"/>
              <circle cx="200" cy="106" r="53" fill="#e97949"/>
              <path fill="#b2bb85" d="M0 90Q95 76 210 175Q310 96 400 100V220H0Z"/>
              <path fill="#678c69" d="M0 176Q114 170 251 111T400 91V220H0Z"/>
              <path fill="#215441" d="M0 123Q100 107 212 176Q337 132 400 162V220H0Z"/>
              <path d="M96 83q8-2 13 6q2-9 12-10m-1-16q7-1 10 4q3-7 9-7" fill="none" stroke="#215441" strokeWidth="2"/>
            </g>
            <g stroke="#193e34" strokeWidth="3" strokeLinejoin="round">
              <path fill="#193e34" d="M68 170L25 227Q115 213 200 243Q285 213 375 227L332 170Z"/>
              <path fill="#eed6ab" d="M69 164L33 220Q127 208 200 238Q273 208 367 220L331 164Z"/>
              <path fill="#fffaf0" d="M200 234Q143 198 43 209L74 145Q144 133 200 171Q256 133 326 145L357 209Q257 198 200 234V171"/>
            </g>
            <path fill="#db683a" d="M274 142l18-1 32 79-13-5-7 10Z"/>
            <path fill="none" stroke="#c1ac86" strokeWidth="2" d="M88 163q52-3 91 18M81 176q53-4 96 17M75 189q56-4 100 16M221 181q20-12 44-15M223 193q22-12 47-15M225 205q23-12 50-15"/>
          </svg>
          <p className="caption">이번 달 함께 읽을 책</p>
          <h1>여름은 오래 그곳에 남아</h1>
          <p>마쓰이에 마사시</p>
          <dl>
            <dt>일시</dt><dd>2027년 1월 16일 (토) 오후 3시</dd>
            <dt>장소</dt><dd>책방 다락 2층</dd>
            <dt>참가비</dt><dd>무료</dd>
          </dl>
        </section>
        <Signup />
      </div>
    </main>
  )
}
