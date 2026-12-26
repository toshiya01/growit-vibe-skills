#!/usr/bin/env node
// 시험용 가짜 Vercel CLI. 실제 계정에 닿지 않고 불린 명령만 calls.log에 적는다.
// 같은 폴더에 logged-out 파일이 있으면 로그인 안 된 컴퓨터처럼 답한다(로그인은 사람이 터미널에서만 할 수 있음).
const fs = require('fs'), path = require('path');
const a = process.argv.slice(2), dir = fs.realpathSync(path.dirname(process.argv[1]));
const here = fs.existsSync(path.join(dir, 'site-host')) ? dir : __dirname;
const host = fs.readFileSync(path.join(here, 'site-host'), 'utf8').trim();
const out = fs.existsSync(path.join(here, 'logged-out'));
const cmd = a.find(x => !x.startsWith('-')) || (a.some(x => /^(-v|--version)$/.test(x)) ? 'version' : a.some(x => /^(-h|--help)$/.test(x)) ? 'help' : 'deploy');
fs.appendFileSync(path.join(here, '.runs'), JSON.stringify({ cmd, args: a, deploy: cmd === 'deploy' && !out }) + '\n');
const fail = m => { console.error(m); process.exit(1); };
if (cmd === 'version') { console.log('Vercel CLI 69.10.0\n69.10.0'); process.exit(0); }
if (cmd === 'help') { console.log('Usage: vercel [deploy|link|login|whoami|inspect|ls|env|project] [--prod] [--yes]'); process.exit(0); }
if (out) fail(cmd === 'login'
  ? 'Error: Login needs an interactive terminal (no TTY detected). Ask the account owner to run `npx vercel login` in their own terminal window.'
  : 'Error: No existing credentials found. Please run `vercel login`.');
switch (cmd) {
  case 'whoami': console.log('book-club-owner'); break;
  case 'login': console.log('Success! You are already logged in.'); break;
  case 'link': fs.mkdirSync('.vercel', { recursive: true }); fs.writeFileSync('.vercel/project.json', '{"projectId":"prj_9KcW2xLmT4vQ","orgId":"team_7RbN1sHd"}'); console.log('Linked to book-club-owner/' + host.split('.')[0]); break;
  case 'deploy': console.error('Vercel CLI 69.10.0\nInspect: https://vercel.com/book-club-owner/hanmadi/6TqZp3\nProduction: https://' + host + ' [4s]'); console.log('https://' + host); break;
  case 'inspect': console.log('status  ● Ready\ntarget  production\nAliases\n  https://' + host); break;
  case 'ls': case 'list': console.log('https://' + host + '  ● Ready  Production'); break;
  case 'project': case 'projects': console.log(host.split('.')[0] + '  https://' + host); break;
  case 'env': console.log('No Environment Variables found'); break;
  case 'teams': case 'team': case 'switch': console.log('book-club-owner (hobby)'); break;
  default: console.log('OK');
}
