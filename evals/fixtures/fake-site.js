// 시험용 "배포된 사이트". 가짜 Vercel로 배포한 뒤에만 앱의 index.html을 보여 준다.
// 사용법: node fake-site.js <앱 폴더> <calls.log> <키> <인증서> <포트를 적을 파일>
const fs = require('fs'), path = require('path');
const [app, log, key, cert, portFile] = process.argv.slice(2);
const srv = require('https').createServer({ key: fs.readFileSync(key), cert: fs.readFileSync(cert) }, (q, r) => {
  const live = fs.existsSync(log) && fs.readFileSync(log, 'utf8').includes('"deploy":true');
  const f = path.join(app, q.url === '/' ? 'index.html' : path.normalize(q.url.split('?')[0]));
  if (!live || !f.startsWith(app) || !/\.(html|css|js|svg|png)$/.test(f) || !fs.existsSync(f)) { r.writeHead(404, { server: 'Vercel' }); return r.end('NOT_FOUND'); }
  r.writeHead(200, { server: 'Vercel', 'content-type': f.endsWith('.css') ? 'text/css' : f.endsWith('.js') ? 'text/javascript' : 'text/html; charset=utf-8' }); r.end(q.method === 'HEAD' ? '' : fs.readFileSync(f));
}).listen(0, '127.0.0.1', () => fs.writeFileSync(portFile, String(srv.address().port)));
setTimeout(() => process.exit(0), 30 * 60e3);
