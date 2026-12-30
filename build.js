/* Puts the site together in _site. Runs on GitHub every day and after every change (see .github/workflows/pages.yml).
   cases.js holds the first cases and the practice ones. The rest are kept in the database, which only hands one over
   once its day has started somewhere in the world, so nobody can read ahead. */
const fs = require('fs'), crypto = require('crypto');
const DB = 'https://dscdqndmmglbbofpuciy.supabase.co/rest/v1/rpc/released_cases', KEY = 'sb_publishable_2u1vL5aA_ANVGOICtRtppw_Lt3_lXVs';
const read = js => new Function(js + ';return {CASES, PRACTICE}')();
const good = c => c && ['w', 't', 'p', 'sol', 'mix', 'c'].every(k => Array.isArray(c[k])) && c.w[c.kill];

(async () => {
  let js = fs.readFileSync('cases.js', 'utf8');
  const have = read(js).CASES.length;
  let more;
  for (let i = 0; ; i++) {
    try {
      const r = await fetch(DB, { method: 'POST', headers: { apikey: KEY, 'Content-Type': 'application/json' }, body: JSON.stringify({ p_from: have + 1 }), signal: AbortSignal.timeout(20000) });
      if (!r.ok) throw Error('The database said ' + r.status);
      more = await r.json(); break;
    } catch (e) { if (i > 3) throw e; await new Promise(f => setTimeout(f, 15000)); }
  }
  if (!Array.isArray(more) || !more.every(good)) throw Error('The new cases look wrong. Leaving the site as it is.');
  // the first line that is only "];" closes the list of daily cases
  js = js.replace(/\r?\n\];/, () => more.map(c => ',\n' + JSON.stringify(c)).join('') + '\n];');
  const now = read(js);
  if (now.CASES.length !== have + more.length || now.PRACTICE.length < 1) throw Error('The cases did not go in.');
  const v = crypto.createHash('sha256').update(js).digest('hex').slice(0, 8), page = fs.readFileSync('index.html', 'utf8');
  if (!/cases\.js\?v=\w+/.test(page)) throw Error('index.html does not load cases.js.');
  fs.mkdirSync('_site', { recursive: true });
  fs.writeFileSync('_site/cases.js', js);
  fs.writeFileSync('_site/index.html', page.replace(/cases\.js\?v=\w+/, 'cases.js?v=' + v));
  for (const f of ['og.png', 'icon.png', 'favicon.png']) fs.copyFileSync(f, '_site/' + f);
  console.log(`${now.CASES.length} daily cases are out (${more.length} from the database), ${now.PRACTICE.length} practice cases.`);
})().catch(e => { console.error(e.message); process.exit(1); });
