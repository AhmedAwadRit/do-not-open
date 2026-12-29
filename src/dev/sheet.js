// Dev only: plays every ending's scene and tiles stills into one picture. Used to check the staging.
export async function sheet(from = 0, n = 20, at = 3.4, cols = 5) {
  const { g, G, S, U, step, begin, pose } = window.__dno, { ENDINGS } = await import('../core/endings.js'); const list = Array.isArray(from) ? from.map((i) => ENDINGS.find((e) => e.id === i)) : ENDINGS.slice(from, from + n), w = 236, h = 150, rows = Math.ceil(list.length / cols), out = document.createElement('canvas'); out.width = cols * (w * 2 + 6); out.height = rows * (h + 18); const x = out.getContext('2d'); x.fillStyle = '#111'; x.fillRect(0, 0, out.width, out.height); const bad = [], real = console.error; console.error = (...a) => { bad.push(a.map((e) => e?.message || e).join(' ')); };
  const shot = (px, py) => { step(0.001); x.drawImage(G.renderer.domElement, px, py, w, h); };
  for (const [i, e] of list.entries()) {
    begin(); step(0.03, false); pose(0.4, 1.2, 0, 1.4, -4); step(0.03, false); g.save.last = []; const px = (i % cols) * (w * 2 + 6), py = Math.floor(i / cols) * (h + 18); let mid = false, k = 0;
    try { g.end(e.id); for (; k < 700 && !S.carded; k++) { step(1 / 24, false); await null; await null; await null; if (!mid && S.t >= at) { mid = true; shot(px, py); } } shot(px + w, py); } catch (err) { bad.push(e.id + ': ' + err.message); }
    x.fillStyle = '#fff'; x.font = '12px sans-serif'; x.fillText(`${e.n} ${e.id}  ${(k / 24).toFixed(1)}s  ${e.scene.door || ''} ${e.scene.cam || ''} ${e.scene.fx || ''}`, px + 3, py + h + 13); if (k >= 700) bad.push(e.id + ' never reaches the card');
  }
  console.error = real; begin(); let v = document.getElementById('sheet'); if (!v) { v = document.createElement('div'); v.id = 'sheet'; v.style.cssText = 'position:fixed;inset:0;background:#111;z-index:99'; document.body.append(v); } out.style.cssText = 'position:static;width:100%;height:auto'; v.replaceChildren(out); return bad;
}
// One ending, frozen at a moment.
export async function still(id, at = 4) { const { g, S, step, begin, pose } = window.__dno; document.getElementById('sheet')?.remove(); begin(); step(0.03, false); pose(0.4, 1.2, 0, 1.4, -4); step(0.03, false); g.save.last = []; g.end(id); for (let k = 0; k < 700 && S.t < at; k++) { step(1 / 30, false); await null; await null; await null; } step(0.001); return id + ' ' + S.t.toFixed(1); }
