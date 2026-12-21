'use strict';
const readline = require('readline');

const tabRe = /^[ \t]*\t[ \t]*/gm;
const geodataRe = /^(\s*geodata-mode\s*:\s*)(true|\x27true\x27|\x22true\x22)(.*)$/gmi;
const shortIdRe = /(?<=\bshort-id\s*:\s*)(?!["\x27{\[\s])([0-9a-fA-F]+)(?=\s*(?:$|[,\s#\}]))/gm;

function patchYamlConfig(content) {
  if (!content.includes('\t')) return content;
  return content.replace(tabRe, (m) => m.replace(/\t/g, '  '));
}

function patchGeodata(content) {
  return content.replace(geodataRe, (m, g1, g2, g3) => g1 + 'false' + g3);
}

function patchShortId(content) {
  return content.replace(shortIdRe, (m, g1) => '"' + g1 + '"');
}

const ops = { tabs: patchYamlConfig, geodata: patchGeodata, shortid: patchShortId };
const rl = readline.createInterface({ input: process.stdin, terminal: false });
rl.on('line', (line) => {
  const req = JSON.parse(line);
  const input = Buffer.from(req.b64, 'base64').toString('utf8');
  const out = ops[req.op](input);
  process.stdout.write(JSON.stringify({ b64: Buffer.from(out, 'utf8').toString('base64') }) + '\n');
});
