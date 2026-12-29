// Walking, looking and pointing. Mouse + keyboard with pointer lock, drag-to-look without it, or touch.
import { THREE } from './gfx.js';
export function createPlayer(G, R, canvas) {
  const cam = G.camera, P = { pos: new THREE.Vector3(0, 0, 3.2), yaw: 0, pitch: 0, vel: new THREE.Vector3(), eye: 1.62, bob: 0, enabled: false, keys: {}, sens: 1, locked: false, stick: { x: 0, y: 0 }, touch: false, onStep: () => {} };
  P.reset = () => { P.pos.set(0, 0, 3.2); P.yaw = 0; P.pitch = -0.02; P.vel.set(0, 0, 0); P.eye = 1.62; P.lean = 0; };
  P.look = (dx, dy) => { P.yaw -= dx * 0.0021 * P.sens; P.pitch = Math.max(-1.45, Math.min(1.45, P.pitch - dy * 0.0021 * P.sens)); };
  const collide = (p, r) => {
    p.x = Math.max(-4.5 + r, Math.min(4.5 - r, p.x)); p.z = Math.max(-4 + r + 0.05, Math.min(4 - r, p.z));
    for (const c of R.colliders) { const nx = Math.max(c[0], Math.min(p.x, c[2])), nz = Math.max(c[1], Math.min(p.z, c[3])), dx = p.x - nx, dz = p.z - nz, d = Math.hypot(dx, dz); if (d < r) { if (d > 1e-5) { p.x = nx + dx / d * r; p.z = nz + dz / d * r; } else { const e = [[p.x - c[0], -1, 0], [c[2] - p.x, 1, 0], [p.z - c[1], 0, -1], [c[3] - p.z, 0, 1]].sort((a, b) => a[0] - b[0])[0]; p.x += e[1] * (e[0] + r); p.z += e[2] * (e[0] + r); } } }
  };
  const f = new THREE.Vector3();
  P.update = (dt, s) => {
    const small = s.small, eye = s.sitting ? 1.16 : small ? 0.17 : 1.62; P.eye += (eye - P.eye) * (1 - Math.exp(-dt * (small ? 2.2 : 7)));
    let mx = 0, mz = 0; const k = P.keys;
    if (P.enabled) { mx = (k.KeyD || k.ArrowRight ? 1 : 0) - (k.KeyA || k.ArrowLeft ? 1 : 0) + P.stick.x; mz = (k.KeyS || k.ArrowDown ? 1 : 0) - (k.KeyW || k.ArrowUp ? 1 : 0) + P.stick.y; }
    const l = Math.hypot(mx, mz); if (l > 1) { mx /= l; mz /= l; }
    const sp = (small ? 0.95 : k.ShiftLeft || k.ShiftRight ? 3.9 : 2.5), sn = Math.sin(P.yaw), cs = Math.cos(P.yaw);
    f.set((mx * cs + mz * sn) * sp, 0, (mz * cs - mx * sn) * sp); P.vel.lerp(f, 1 - Math.exp(-dt * 11)); P.moving = l > 0.05;
    if (!s.sitting) { P.pos.addScaledVector(P.vel, dt); collide(P.pos, small ? 0.07 : 0.27); } else { P.pos.x += (2.6 - P.pos.x) * Math.min(1, dt * 6); P.pos.z += (0.12 - P.pos.z) * Math.min(1, dt * 6); }
    const v = P.vel.length(); if (!s.sitting) { const o = P.bob; P.bob += v * dt * (small ? 6 : 2.5); if (v > 0.6 && Math.floor(o / Math.PI) !== Math.floor(P.bob / Math.PI)) P.onStep(); }
    cam.position.set(P.pos.x, P.eye + Math.sin(P.bob * 2) * 0.012 * Math.min(1, v) * (small ? 0.3 : 1), P.pos.z); cam.rotation.set(P.pitch, P.yaw, Math.sin(P.bob) * 0.0025 * Math.min(1, v));
  };
  P.face = (x, y, z) => { const dx = x - P.pos.x, dy = y - P.eye, dz = z - P.pos.z; P.yaw = Math.atan2(-dx, -dz); P.pitch = Math.atan2(dy, Math.hypot(dx, dz)); };
  P.lock = () => { if (P.touch || P.noLock) return; const fail = () => { if (P.everLocked) { clearTimeout(P.retry); P.retry = setTimeout(() => !document.pointerLockElement && canvas.requestPointerLock?.()?.catch?.(() => {}), 1300); } else P.noLock = true; }; try { canvas.requestPointerLock?.()?.catch?.(fail); } catch { fail(); } };
  P.unlock = () => document.pointerLockElement && document.exitPointerLock();
  return P;
}
