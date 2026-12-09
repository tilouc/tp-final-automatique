const fs = require('fs');
const path = require('path');
const { Document, Packer, Paragraph, TextRun, ImageRun, Table, TableRow, TableCell, AlignmentType,
  HeadingLevel, WidthType, ShadingType, BorderStyle, LevelFormat, Footer, PageNumber, TableOfContents, PageBreak } = require('docx');

const FIG = path.join(__dirname, '..', 'figures');
const CAP = path.join(__dirname, '..', 'captures');
// schemas redessines remplaces par les vrais schemas Simulink quand ils existent
const SCHEMAS = { 'schema_fig2.png': 'cap_fig7_schema.png', 'schema_fig9.png': 'cap_fig9_schema.png',
  'schema_fig11.png': 'cap_fig11_schema.png', 'schema_fig13.png': 'cap_fig13_schema.png',
  'schema_fig14.png': 'cap_fig14_kc10_schema.png', 'schema_fig16.png': 'cap_fig16_pi_schema.png',
  'q3_black.png': 'cap_q3_black.png', 'q5_step_bf.png': 'cap_q5_step.png' };
const capExiste = (f) => fs.existsSync(path.join(CAP, f));
const FONT = 'Calibri';
const W = 9638; // largeur utile A4 avec marges de 1134 DXA

function runs(text, opts = {}) {
  // **gras** et _italique_ simples
  const out = []; const re = /(\*\*[^*]+\*\*)/g; let last = 0, m;
  while ((m = re.exec(text))) {
    if (m.index > last) out.push(new TextRun({ text: text.slice(last, m.index), ...opts }));
    const t = m[0];
    if (t.startsWith('**')) out.push(new TextRun({ text: t.slice(2, -2), bold: true, ...opts }));
    else out.push(new TextRun({ text: t.slice(1, -1), italics: true, ...opts }));
    last = m.index + t.length;
  }
  if (last < text.length) out.push(new TextRun({ text: text.slice(last), ...opts }));
  return out;
}
const P = (t, o = {}) => new Paragraph({ children: runs(t), spacing: { after: 120, line: 276 }, alignment: AlignmentType.JUSTIFIED, ...o });
const EQ = (t) => new Paragraph({ children: [new TextRun({ text: t, font: 'Cambria Math', size: 24 })], alignment: AlignmentType.CENTER, spacing: { before: 80, after: 160 } });
const H1 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun(t)] });
const H2 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun(t)] });
const BUL = (t) => new Paragraph({ numbering: { reference: 'puces', level: 0 }, children: runs(t), spacing: { after: 60 } });
const CODE = (lines) => lines.map((l, i) => new Paragraph({
  children: [new TextRun({ text: l || ' ', font: 'Consolas', size: 18 })],
  shading: { type: ShadingType.CLEAR, fill: 'F2F2F2' }, spacing: { after: 0, before: i === 0 ? 80 : 0 },
  indent: { left: 200 } }));
let figN = 0;
function IMG(file, caption, wpx = 520, dir = FIG) {
  if (dir === FIG && SCHEMAS[file] && capExiste(SCHEMAS[file])) { file = SCHEMAS[file]; dir = CAP; }
  const buf = fs.readFileSync(path.join(dir, file));
  const w = buf.readUInt32BE(16), h = buf.readUInt32BE(20);
  figN++;
  return [
    new Paragraph({ alignment: AlignmentType.CENTER, keepNext: true, spacing: { before: 120, after: 60 },
      children: [new ImageRun({ type: 'png', data: buf, transformation: { width: wpx, height: Math.round(wpx * h / w) },
        altText: { title: caption, description: caption, name: file } })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 },
      children: [new TextRun({ text: `Figure ${figN} : ${caption}`, italics: true, size: 18, color: '44546A' })] }),
  ];
}
const border = { style: BorderStyle.SINGLE, size: 4, color: '999999' };
const borders = { top: border, bottom: border, left: border, right: border };
function TABLE(head, rows, widths) {
  const mk = (cells, isHead) => new TableRow({ tableHeader: isHead, children: cells.map((c, i) => new TableCell({
    borders, width: { size: widths[i], type: WidthType.DXA },
    shading: isHead ? { fill: 'D9E2F3', type: ShadingType.CLEAR } : undefined,
    margins: { top: 60, bottom: 60, left: 100, right: 100 },
    children: [new Paragraph({ alignment: i === 0 ? AlignmentType.LEFT : AlignmentType.CENTER, children: runs(String(c), { bold: isHead, size: 20 }) })] })) });
  return [new Table({ width: { size: widths.reduce((a, b) => a + b, 0), type: WidthType.DXA }, columnWidths: widths,
    rows: [mk(head, true), ...rows.map(r => mk(r, false))] }), new Paragraph({ spacing: { after: 120 }, children: [] })];
}
function QUESTION(num, text) {
  return [new Table({ width: { size: W, type: WidthType.DXA }, columnWidths: [1500, W - 1500], rows: [new TableRow({ children: [
    new TableCell({ borders, width: { size: 1500, type: WidthType.DXA }, shading: { fill: 'D9D9D9', type: ShadingType.CLEAR },
      margins: { top: 80, bottom: 80, left: 100, right: 100 }, children: [new Paragraph({ children: [new TextRun({ text: `Question ${num}`, bold: true })] })] }),
    new TableCell({ borders, width: { size: W - 1500, type: WidthType.DXA }, shading: { fill: 'EDEDED', type: ShadingType.CLEAR },
      margins: { top: 80, bottom: 80, left: 100, right: 100 }, children: text.map(t => new Paragraph({ children: runs(t, { italics: true }) })) }),
  ] })] }), new Paragraph({ spacing: { after: 80 }, children: [] })];
}
const REP = (t) => new Paragraph({ children: [new TextRun({ text: t, bold: true, color: '1F3864' })], spacing: { before: 120, after: 80 }, keepNext: true });

const c = JSON.parse(fs.readFileSync(path.join(__dirname, 'contenu.json'), 'utf8'));
const body = [];
for (const b of c) {
  const [k, ...a] = b;
  if (k === 'h1') body.push(H1(a[0]));
  else if (k === 'h2') body.push(H2(a[0]));
  else if (k === 'p') body.push(P(a[0]));
  else if (k === 'eq') body.push(EQ(a[0]));
  else if (k === 'li') a[0].forEach(t => body.push(BUL(t)));
  else if (k === 'code') body.push(...CODE(a[0]), new Paragraph({ spacing: { after: 120 }, children: [] }));
  else if (k === 'img') body.push(...IMG(a[0], a[1], a[2]));
  else if (k === 'cap') {
    const f = capExiste(a[0]) ? a[0] : a[0].replace(/\.png$/, '_trace.png');
    if (capExiste(f)) body.push(...IMG(f, a[1], a[2] || 460, CAP));
  }
  else if (k === 'table') body.push(...TABLE(a[0], a[1], a[2]));
  else if (k === 'q') body.push(...QUESTION(a[0], a[1]));
  else if (k === 'rep') body.push(REP(a[0] || 'Réponse'));
  else if (k === 'pb') body.push(new Paragraph({ children: [new PageBreak()] }));
}

const cover = [
  new Paragraph({ spacing: { before: 2400 }, alignment: AlignmentType.CENTER, children: [new TextRun({ text: 'JUNIA HEI · ISEN · ISA', size: 24, color: '5B2C83', bold: true })] }),
  new Paragraph({ spacing: { before: 600 }, alignment: AlignmentType.CENTER, children: [new TextRun({ text: 'Compte rendu de TP', size: 32 })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 }, children: [new TextRun({ text: 'Automatique continue', size: 52, bold: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: "Asservissement en position du pilote automatique d'un navire", size: 26, italics: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 1600 }, children: [new TextRun({ text: 'Réalisé par : ', size: 24 }), new TextRun({ text: 'CAMARA Serge Louis Klondie', size: 24, bold: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 200 }, children: [new TextRun({ text: 'Groupe : ________      Date : ________      Enseignant : ____________________', size: 22 })] }),
  new Paragraph({ children: [new PageBreak()] }),
];

const doc = new Document({
  creator: 'Compte rendu TP', title: 'Compte rendu TP Automatique continue',
  styles: {
    default: { document: { run: { font: FONT, size: 22 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 32, bold: true, color: '1F3864' }, paragraph: { spacing: { before: 360, after: 160 }, keepNext: true, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 26, bold: true, color: '2F5496' }, paragraph: { spacing: { before: 240, after: 120 }, keepNext: true, outlineLevel: 1 } },
    ],
  },
  numbering: { config: [{ reference: 'puces', levels: [{ level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT,
    style: { paragraph: { indent: { left: 540, hanging: 270 } } } }] }] },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1134, bottom: 1134, left: 1134, right: 1134 } } },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [
      new TextRun({ text: 'TP Automatique continue · page ', size: 18, color: '808080' }),
      new TextRun({ children: [PageNumber.CURRENT], size: 18, color: '808080' })] })] }) },
    children: [...cover, ...body],
  }],
});
Packer.toBuffer(doc).then(b => { fs.writeFileSync(path.join(__dirname, 'Compte_rendu_TP_Automatique_continue.docx'), b); console.log('ok'); });
