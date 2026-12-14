const registry = new Map();

export function getSession(sessionId) {
  return registry.get(sessionId) || null;
}

export function listActiveSessionIds() {
  return [...registry.keys()];
}

export function setSession(sessionId, entry) {
  registry.set(sessionId, entry);
  return entry;
}

export function clearReconnectTimer(sessionId) {
  const entry = registry.get(sessionId);
  if (entry?.reconnectTimer) {
    clearTimeout(entry.reconnectTimer);
    entry.reconnectTimer = null;
  }
}

export function disposeSession(sessionId) {
  const entry = registry.get(sessionId);
  if (!entry) return;
  entry.manualStop = true;
  if (entry.reconnectTimer) {
    clearTimeout(entry.reconnectTimer);
    entry.reconnectTimer = null;
  }
  if (entry.sock) {
    try {
      entry.sock.ev.removeAllListeners();
      entry.sock.end(new Error('Session replaced or disposed'));
    } catch {
      // ignore teardown error
    }
  }
  registry.delete(sessionId);
}
