// Onay çiftlerinin tek standardı: "yapma" butonu (Vazgeç/Reddet…) SOLDA ve `btn-cancel`,
// eylem SAĞDA. Karar: docs/decisions/components.md → "Onay butonları".
import { readFileSync, readdirSync } from 'node:fs';

const files = ['src/App.tsx', ...readdirSync('src/components').filter((f) => f.endsWith('.tsx')).map((f) => `src/components/${f}`)];
const IPTAL = /(Vazgeç|Reddet|Hayır|CHAT_RULES_CANCEL\})\s*<\/button>$/;
const errors: string[] = [];
let pairs = 0;
let cancels = 0;

for (const file of files) {
  const src = readFileSync(file, 'utf8');
  // Sınıfı sabitten alan butonlar (`className={BTN_CANCEL}`) için sabiti yerine koy.
  const constants = new Map([...src.matchAll(/const (\w+) =\s*'([^']*)'/g)].map((m) => [m[1], m[2]]));
  const buttons = [...src.matchAll(/<button\b[\s\S]*?<\/button>/g)].map((m) => ({
    text: m[0].replace(/className=\{(\w+)\}/, (all, name: string) => (constants.has(name) ? `className="${constants.get(name)}"` : all)),
    start: m.index,
    end: m.index + m[0].length,
    line: src.slice(0, m.index).split('\n').length,
  }));
  buttons.forEach((b, i) => {
    const filled = /\bbtn-(raised|cancel)/.test(b.text);
    if (IPTAL.test(b.text) && filled) {
      cancels++;
      if (!/\bbtn-cancel\b/.test(b.text)) errors.push(`${file}:${b.line} — "yapma" butonu btn-cancel değil`);
    }
    if (!/\bbtn-cancel\b/.test(b.text)) return;
    // Aynı satırdaki komşu: arada kapanan/açılan kap yok (yalnız yorum ve koşul parantezi).
    const sibling = (a: number, z: number) => a >= 0 && !/<\/?\w/.test(src.slice(a, z).replace(/\{\/\*[\s\S]*?\*\/\}/g, ''));
    const prev = buttons[i - 1];
    const next = buttons[i + 1];
    if (prev && sibling(prev.end, b.start) && /\bflex-/.test(prev.text)) errors.push(`${file}:${b.line} — "yapma" butonu SAĞDA`);
    if (next && sibling(b.end, next.start)) pairs++;
  });
}

// Tarama boşa düşerse kapı sessizce yeşil kalmasın (31 Aralık 2026'daki sayım: 41 çift).
if (pairs < 30) errors.push(`yalnızca ${pairs} çift bulundu — tarama bozulmuş olabilir`);
if (errors.length) {
  console.error(errors.join('\n'));
  process.exit(1);
}
console.log(`✓ ${pairs} onay çifti: "yapma" solda + btn-cancel (${cancels} Vazgeç/Reddet/Hayır)`);
