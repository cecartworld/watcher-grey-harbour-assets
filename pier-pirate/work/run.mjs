import pw from '/workspace/node_modules/playwright-core/index.js';
import fs from 'fs';
const code = fs.readFileSync(0,'utf8');
const b = await pw.chromium.connectOverCDP('http://127.0.0.1:9224');
const ctx = b.contexts()[0];
let p = ctx.pages().find(x=>!x.url().startsWith('chrome') && !x.url().startsWith('devtools'));
if (!p) p = await ctx.newPage();
const AsyncFunction = Object.getPrototypeOf(async function(){}).constructor;
try { const r = await new AsyncFunction('p','ctx','fs', code)(p, ctx, fs); if (r!==undefined) console.log(typeof r==='string'?r:JSON.stringify(r,null,1)); }
catch(e){ console.log('ERR', e.message.slice(0,2000)); }
process.exit(0);
