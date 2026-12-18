// VEILBREAK EDIT START - Server-side chat settings & tabs persistence
import { storage } from 'common/storage';

type ServerBackupPayload = {
  updatedAt?: number;
  panelSettings?: Record<string, any>;
  chatState?: Record<string, any>;
};

const META_KEY = 'veilbreak-sync-meta';
let serverBackup: ServerBackupPayload | null = null;
let backupResolver: ((value: ServerBackupPayload | null) => void) | null = null;
let allowServerBackup = false;

const backupPromise = new Promise<ServerBackupPayload | null>((resolve) => {
  backupResolver = resolve;
  setTimeout(() => {
    if (backupResolver) {
      backupResolver(serverBackup);
      backupResolver = null;
    }
  }, 4000);
});

let syncTimer: ReturnType<typeof setTimeout> | null = null;

export function enableServerSettingsBackup(): void {
  allowServerBackup = true;
}

export function handleServerSettingsRestore(payload: unknown): void {
  if (!payload || typeof payload !== 'object') return;
  serverBackup = payload as ServerBackupPayload;
  allowServerBackup = true;
  if (backupResolver) {
    backupResolver(serverBackup);
    backupResolver = null;
  }
}

export async function getServerBackup(): Promise<ServerBackupPayload | null> {
  if (serverBackup) return serverBackup;
  return backupPromise;
}

export async function getLocalSyncTimestamp(): Promise<number> {
  try {
    const meta = await storage.get(META_KEY);
    if (meta && typeof meta.updatedAt === 'number') {
      return meta.updatedAt;
    }
  } catch {
    // Ignore storage read errors
  }
  return 0;
}

export async function setLocalSyncTimestamp(updatedAt: number): Promise<void> {
  try {
    await storage.set(META_KEY, { updatedAt });
  } catch {
    // Ignore storage write errors
  }
}

export function scheduleServerSettingsBackup(markDirty = false): void {
  if (!allowServerBackup) return;
  if (syncTimer) {
    clearTimeout(syncTimer);
  }
  syncTimer = setTimeout(async () => {
    syncTimer = null;
    try {
      const [panelSettings, chatState] = await Promise.all([
        storage.get('panel-settings'),
        storage.get('chat-state'),
      ]);
      if (!panelSettings && !chatState) return;
      let updatedAt = await getLocalSyncTimestamp();
      if (markDirty || !updatedAt) {
        updatedAt = Date.now();
        await setLocalSyncTimestamp(updatedAt);
      }
      Byond.sendMessage('settings/backup', {
        updatedAt,
        panelSettings,
        chatState,
      });
    } catch {
      // Ignore transient storage errors during shutdown/reconnect
    }
  }, 800);
}
// VEILBREAK EDIT END
