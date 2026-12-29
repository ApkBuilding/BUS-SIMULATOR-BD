const http = require("node:http");
const { WebSocketServer, WebSocket } = require("ws");
const crypto = require("node:crypto");

const PORT = Number(process.env.PORT || 10000);
const MAX_PLAYERS_PER_ROOM = 16;
const rooms = new Map();
const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "content-type": "application/json" });
    return res.end(JSON.stringify({ ok: true, service: "busbd-multiplayer", rooms: rooms.size }));
  }
  res.writeHead(200, { "content-type": "text/plain" });
  res.end("BUSBD multiplayer server");
});
const wss = new WebSocketServer({ server, maxPayload: 16 * 1024, perMessageDeflate: false });

function send(ws, data) {
  if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(data));
}
function roomFor(id) {
  if (!rooms.has(id)) rooms.set(id, new Set());
  return rooms.get(id);
}
function broadcast(room, sender, data) {
  for (const peer of room) if (peer !== sender) send(peer, data);
}
wss.on("connection", (ws) => {
  ws.playerId = crypto.randomUUID();
  ws.roomId = null;
  send(ws, { type: "welcome", playerId: ws.playerId, maxPlayersPerRoom: MAX_PLAYERS_PER_ROOM });
  ws.on("message", (raw) => {
    let msg;
    try { msg = JSON.parse(raw.toString()); } catch { return send(ws, { type: "error", message: "Invalid JSON" }); }
    if (!msg || typeof msg.type !== "string") return;
    if (msg.type === "join") {
      const id = String(msg.room || "public").replace(/[^a-zA-Z0-9_-]/g, "").slice(0, 32) || "public";
      if (ws.roomId) {
        const old = rooms.get(ws.roomId);
        if (old) { old.delete(ws); broadcast(old, ws, { type: "player_left", playerId: ws.playerId }); if (!old.size) rooms.delete(ws.roomId); }
      }
      const room = roomFor(id);
      if (room.size >= MAX_PLAYERS_PER_ROOM) return send(ws, { type: "error", message: "Room is full" });
      room.add(ws); ws.roomId = id;
      send(ws, { type: "joined", room: id, players: [...room].filter(p => p !== ws).map(p => p.playerId) });
      broadcast(room, ws, { type: "player_joined", playerId: ws.playerId });
    } else if (msg.type === "state" && ws.roomId) {
      const p = msg.position || {};
      const safe = {
        x: Number(p.x), y: Number(p.y), z: Number(p.z),
        yaw: Number(p.yaw), speed: Number(p.speed)
      };
      if (Object.values(safe).some(v => !Number.isFinite(v))) return;
      if (Math.abs(safe.x) > 100000 || Math.abs(safe.y) > 10000 || Math.abs(safe.z) > 100000 || Math.abs(safe.speed) > 100) return;
      broadcast(rooms.get(ws.roomId), ws, { type: "state", playerId: ws.playerId, position: safe });
    } else if (msg.type === "ping") send(ws, { type: "pong", at: Date.now() });
  });
  ws.on("close", () => {
    if (!ws.roomId) return;
    const room = rooms.get(ws.roomId);
    if (room) { room.delete(ws); broadcast(room, ws, { type: "player_left", playerId: ws.playerId }); if (!room.size) rooms.delete(ws.roomId); }
  });
});
server.listen(PORT, "0.0.0.0", () => console.log("BUSBD multiplayer listening on", PORT));
