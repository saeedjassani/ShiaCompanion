// node make.js <name>                 builds out/<name>.mp4 from shorts.json
// node make.js <name> stills 0,8,25   writes out/<name>_<t>.png, to check the layout first
const { execFileSync, spawn } = require('child_process');
const fs = require('fs'), path = require('path');
let chromium;
try { ({ chromium } = require('../../../test_visual/node_modules/playwright')); }
catch (e) { ({ chromium } = require('playwright')); }
const AUDIO = 'https://pub-ee9041af06e644c2932c50c137c28aef.r2.dev/';
const FPS = 30, JOBS = 4, OUT = path.join(__dirname, 'out');
const [,, name, mode, times] = process.argv;
const C = JSON.parse(fs.readFileSync(path.join(__dirname, 'shorts.json')))[name];
if (!C) { console.error('No such Short in shorts.json:', name); process.exit(1); }
const ff = args => execFileSync('ffmpeg', ['-v', 'error', '-y', ...args], { stdio: 'inherit' });

async function open(browser) {
  const page = await browser.newPage({ viewport: { width: 1080, height: 1920 } });
  await page.goto('file://' + path.join(__dirname, 'template.html'));
  await page.evaluate(c => setup(c), C);
  return page;
}

async function part(browser, from, to, file) {
  const page = await open(browser);
  const enc = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'image2pipe', '-framerate', FPS, '-i', '-', '-c:v', 'libx264',
    '-pix_fmt', 'yuv420p', '-crf', '17', '-preset', 'fast', '-threads', '1', file], { stdio: ['pipe', 'inherit', 'inherit'] });
  const closed = new Promise((ok, no) => enc.on('close', c => c ? no(new Error('ffmpeg exited ' + c)) : ok()));
  for (let f = from; f < to; f++) {
    await page.evaluate(t => render(t), f / FPS);
    if (!enc.stdin.write(await page.screenshot({ type: 'jpeg', quality: 95 }))) await new Promise(r => enc.stdin.once('drain', r));
  }
  enc.stdin.end();
  await closed;
}

(async () => {
  execFileSync('python3', [path.join(__dirname, 'check.py'), name], { stdio: 'inherit' });
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await chromium.launch({ args: ['--allow-file-access-from-files'] });
  if (mode === 'stills') {
    const page = await open(browser);
    for (const t of times.split(',')) {
      await page.evaluate(t => render(t), +t);
      await page.screenshot({ path: path.join(OUT, `${name}_${t}.png`) });
    }
    return browser.close();
  }
  const frames = Math.round(C.length * FPS), parts = [];
  await Promise.all(Array.from({ length: JOBS }, (_, i) => {
    parts.push(path.join(OUT, `${name}.part${i}.mp4`));
    return part(browser, Math.round(frames * i / JOBS), Math.round(frames * (i + 1) / JOBS), parts[i]);
  }));
  await browser.close();
  const mp3 = path.join(OUT, C.audio), list = path.join(OUT, name + '.txt');
  if (!fs.existsSync(mp3)) execFileSync('curl', ['-sSf', '-o', mp3, AUDIO + C.audio], { stdio: 'inherit' });
  fs.writeFileSync(list, parts.map(p => `file '${p}'\n`).join(''));
  const take = C.audioTo - C.audioFrom, lead = C.intro - .1;
  ff(['-f', 'concat', '-safe', '0', '-i', list, '-ss', C.audioFrom - .1, '-t', take, '-i', mp3, '-filter_complex',
    `[1:a]afade=t=in:d=0.2,loudnorm=I=-14:TP=-1.5,afade=t=out:st=${take - C.fadeOut}:d=${C.fadeOut},` +
    `adelay=${Math.round(lead * 1000)}:all=1,aresample=48000,apad=whole_dur=${C.length}[a]`,
    '-map', '0:v', '-map', '[a]', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-ac', '2', '-t', C.length,
    '-movflags', '+faststart', path.join(OUT, name + '.mp4')]);
  [...parts, list].forEach(f => fs.unlinkSync(f));
  console.log('Made', path.join(OUT, name + '.mp4'));
})().catch(e => { console.error(e); process.exit(1); });
