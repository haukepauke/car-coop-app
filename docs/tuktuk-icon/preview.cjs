// Render legacy launcher icons and the preview from the Android adaptive layers.
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const res = path.resolve(__dirname, '../../android/app/src/main/res');
const read = p => fs.readFileSync(path.join(res, p));
const source = read('drawable-nodpi/paper_tuktuk.png').toString('base64');
const inset = 108 * Number(read("drawable/paper_foreground.xml").toString().match(/inset="([0-9.]+)%"/)[1]) / 100;
const size = 108 - 2*inset;
const mono = read('drawable/paper_monochrome.xml').toString().match(/pathData="([^"]+)"/)[1];
const bg = [...read('drawable/paper_sunrise.xml').toString().matchAll(/fillColor="([^"]+)" android:pathData="([^"]+)"/g)].map(([,color,d])=>'<path fill="'+color+'" d="'+d+'"/>').join('');
const masks = {
  Circle:'<circle cx="54" cy="54" r="36"/>',
  Rounded:'<rect x="18" y="18" width="72" height="72" rx="14"/>',
  Squircle:'<path d="M54 18 C82 18 90 26 90 54 S82 90 54 90 S18 82 18 54 S26 18 54 18Z"/>',
  Teardrop:'<path d="M54 18 A36 36 0 1 0 54 90 H90 V54 A36 36 0 0 0 54 18Z"/>',
  Square:'<rect x="18" y="18" width="72" height="72"/>'
};
function icon(mask,x,y,w,kind='color'){
  return `<g transform="translate(${x} ${y}) scale(${w/72}) translate(-18 -18)" clip-path="url(#${mask})"><use xlink:href="#${kind}"/></g>`;
}
const color = `<g id="color">${bg}<image x="${inset}" y="${inset}" width="${size}" height="${size}" xlink:href="data:image/png;base64,${source}"/></g>`;
const legacy = `<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="18 18 72 72">
  <defs><clipPath id="Rounded">${masks.Rounded}</clipPath>${color}</defs>
  ${icon('Rounded',18,18,72)}
</svg>`;
const temp = fs.mkdtempSync(path.join(require('node:os').tmpdir(), 'paper-icon-'));
const input = path.join(temp, 'legacy.svg');
fs.writeFileSync(input, legacy);
try {
  for (const [density, px] of Object.entries({mdpi:48, hdpi:72, xhdpi:96, xxhdpi:144, xxxhdpi:192})) {
    const output = path.join(res, 'mipmap-' + density, 'ic_launcher.png');
    execFileSync('rsvg-convert', ['-w', String(px), '-h', String(px), '-o', output, input]);
  }
} finally {
  fs.unlinkSync(input);
  fs.rmdirSync(temp);
}
const doc = `<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1040" height="636" viewBox="0 0 1040 636">
<defs>
${Object.entries(masks).map(([k,v])=>'<clipPath id="'+k+'">'+v+'</clipPath>').join('')}
${color}
<g id="mint"><rect width="108" height="108" fill="#b3ecd9"/><path fill="#084f48" fill-rule="evenodd" d="${mono}"/></g>
<g id="plum"><rect width="108" height="108" fill="#55213b"/><path fill="#ffc5d4" fill-rule="evenodd" d="${mono}"/></g>
</defs>
<rect width="1040" height="636" rx="24" fill="#fff7e7"/>
<g fill="#271e22" font-family="DejaVu Sans" font-weight="bold">
<text x="54" y="70" font-family="DejaVu Serif" font-size="42" letter-spacing="-2">Car <tspan fill="#b71e4b">Coop</tspan></text>
<text x="982" y="62" text-anchor="end" font-size="15" letter-spacing="2" fill="#08665e">ANDROID  /  LAUNCHER ICON</text>
<path d="M52 96H988" stroke="#271e22" stroke-width="2"/>
${icon('Circle',52,146,340)}
<text x="52" y="538" font-size="25" font-family="DejaVu Serif">The Paper tuk-tuk</text>
<text x="52" y="571" font-weight="normal" font-size="17">Website artwork on a golden sunburst</text>
<text x="456" y="155" font-size="14" letter-spacing="2" fill="#08665e">LAUNCHER SHAPES</text>
${Object.keys(masks).map((m,i)=>icon(m,456+i*110,185,88)+`<text x="${500+i*110}" y="302" font-size="13" text-anchor="middle">${m}</text>`).join('')}
<rect x="452" y="350" width="536" height="218" rx="22" fill="#271e22"/>
<g fill="#fff7e7" font-size="14" letter-spacing="1.5">
<text x="482" y="396">THEMED ICONS</text><text x="767" y="396">SMALL SIZES</text>
${icon('Circle',482,430,92,'mint')}${icon('Squircle',602,430,92,'plum')}
${[48,36,24].map((w,i)=>icon('Circle',788+i*69-w/2,462-w/2,w)+`<text x="${788+i*69}" y="518" text-anchor="middle" font-weight="normal" font-size="13">${w}px</text>`).join('')}
</g></g></svg>`;
fs.writeFileSync(path.join(__dirname, 'proposal.svg'), doc);
execFileSync('rsvg-convert', ['-o', path.join(__dirname, 'proposal.png'), path.join(__dirname, 'proposal.svg')]);
