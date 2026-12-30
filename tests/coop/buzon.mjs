// Punto de encuentro de mentira para probar sin internet: node buzon.mjs [puerto]   (necesita el paquete ws)
import { createRequire } from 'module';
const { WebSocketServer } = createRequire(process.env.WS_DIR + '/')('ws');
const subs = new Map();
const len = n => { const o = []; do { o.push((n & 127) | (n > 127 ? 128 : 0)); n >>= 7; } while (n); return o; };
let count = 0, bytes = 0;
new WebSocketServer({ port: +(process.argv[2] || 18084), handleProtocols: () => 'mqtt' }).on('connection', ws => {
  let buf = Buffer.alloc(0);
  ws.on('close', () => subs.delete(ws));
  ws.on('message', d => {
    buf = Buffer.concat([buf, d]);
    for (;;) {
      let size = 0, i = 1, s = 0;
      for (;; i++) { if (i >= buf.length) return; size |= (buf[i] & 127) << s; s += 7; if (buf[i] < 128) { i++; break; } }
      if (buf.length < i + size) return;
      const kind = buf[0] >> 4, body = buf.subarray(i, i + size), all = buf.subarray(0, i + size); buf = buf.subarray(i + size);
      if (kind === 1) ws.send(Buffer.from([0x20, 2, 0, 0]));
      if (kind === 12) ws.send(Buffer.from([0xD0, 0]));
      if (kind === 8) { subs.set(ws, body.subarray(4, 4 + body.readUInt16BE(2)).toString()); ws.send(Buffer.from([0x90, 3, body[0], body[1], 0])); }
      if (kind === 3) { count++; bytes += all.length; const t = body.subarray(2, 2 + body.readUInt16BE(0)).toString(); for (const [w, q] of subs) if (q === t) w.send(all); }
    }
  });
});
process.on('SIGTERM', () => { console.log(`mensajes ${count} bytes ${bytes}`); process.exit(0); });
