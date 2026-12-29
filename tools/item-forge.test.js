// Run: node tools/item-forge.test.js
const assert = require('assert');
const html = require('fs').readFileSync(__dirname + '/item-forge.html', 'utf8');
const core = html.match(/<script id="core">([\s\S]*?)<\/script>/)[1];
const f = new Function(core + 'return {parseDb, parseInfo, nextId, buildFiles, sprFrame, field}')();

const [a] = f.parseDb('Body:\n# c\n  - Id: 501\n    AegisName: Red_Potion\n    Name: Red Potion\n    Script: |\n      itemheal 1,0;\nFooter:\n  Imports:\n');
assert.equal(a.id, 501);
assert.equal(f.field(a.block, 'Name'), 'Red Potion');
assert(!a.block.includes('Imports'));

const info = f.parseInfo('tbl = {\n [501] = {\n identifiedResourceName = "x",\n identifiedDescriptionName = { "a", "b" },\n slotCount = 2,\n ClassNum = 3 } }');
assert.deepEqual(info[501], { res: 'x', desc: 'a\nb', slots: 2, classNum: 3 });
assert.equal(f.nextId([50001, 50002]), 50003);

const out = f.buildFiles([{ ...a, id: 50001, aegis: 'K', name: 'A "b"', category: 'Pots!', buy: '9', weight: '', res: 'x', desc: 'd', slots: 0, classNum: 0 }],
  { name: 'S', sprite: '4_F_KAFRA1', map: 'prontera', x: 1, y: 2 });
assert(out['db/item_db.yml'].includes('  - Id: 50001\n    AegisName: K\n    Name: "A \\"b\\""'));
assert(out['db/item_db.yml'].includes('      itemheal 1,0;\n    Buy: 9\n'));
assert(out['npc/koci_shop.txt'].includes('koci_shop0\t-1,50001:-1'));
assert(out['npc/koci_shop.txt'].includes('select("Pots")'));
JSON.parse(out['mod.json']);

// 2x2 v2.1 sprite: one red pixel, three transparent
const spr = new Uint8Array(8 + 4 + 2 + 3 + 1024);
spr.set([0x53, 0x50, 1, 2, 1, 0, 0, 0, 2, 0, 2, 0, 3, 0, 1, 0, 3]);
spr.set([255, 0, 0, 0], spr.length - 1024 + 4);
assert.deepEqual([...f.sprFrame(spr.buffer).rgba.slice(0, 8)], [255, 0, 0, 255, 0, 0, 0, 0]);
console.log('ok');
