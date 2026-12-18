import { storage } from 'common/storage';
import { useAtom, useAtomValue } from 'jotai';
import { useEffect } from 'react';
import { highlightsAtom, settingsAtom, settingsLoadedAtom } from './atoms';
import { generalSettingsHandler } from './helpers';
// VEILBREAK EDIT START - Chat settings server sync
import { enableServerSettingsBackup, getLocalSyncTimestamp, getServerBackup, scheduleServerSettingsBackup, setLocalSyncTimestamp } from './serverSync';
// VEILBREAK EDIT END
import { startSettingsMigration } from './migration';
import { setDisplayScaling } from './scaling';
import type { SettingsState } from './types';

/** Custom hook that handles loading and updating settings from storage. */
export function useSettings() {
  const [settings, setSettings] = useAtom(settingsAtom);
  const highlights = useAtomValue(highlightsAtom);

  const [loaded, setLoaded] = useAtom(settingsLoadedAtom);

  /** Load and migrate settings */
  useEffect(() => {
    if (loaded) return;

    async function fetchSettings(): Promise<void> {
      try {
        // VEILBREAK EDIT START - Restore panel settings from server backup if missing or newer
        let storedSettings = await storage.get('panel-settings');
        const [backup, localUpdatedAt] = await Promise.all([
          getServerBackup(),
          getLocalSyncTimestamp(),
        ]);
        const serverUpdatedAt = backup?.updatedAt ?? 0;
        if (backup?.panelSettings && (!storedSettings || serverUpdatedAt > localUpdatedAt)) {
          storedSettings = backup.panelSettings;
          if (serverUpdatedAt > 0) {
            await setLocalSyncTimestamp(serverUpdatedAt);
          }
          console.log('Restored panel settings from server backup');
        }
        // VEILBREAK EDIT END
        console.log('Loaded panel settings from storage:', storedSettings);
        startSettingsMigration(storedSettings);
        // VEILBREAK EDIT START - Enable server backup after initial migration
        enableServerSettingsBackup();
        if (storedSettings && !backup?.panelSettings) {
          scheduleServerSettingsBackup(true);
        }
        // VEILBREAK EDIT END
      } catch (error) {
        console.error('Failed to load panel settings:', error);
      }
    }

    fetchSettings();
    setDisplayScaling();
    setLoaded(true);
  }, []);

  function storeSettings(update: SettingsState): void {
    setSettings(update);
    console.log('Updated panel settings:', update);
    storage.set('panel-settings', { ...update, ...highlights });
    // VEILBREAK EDIT START - Sync updated panel settings to server
    enableServerSettingsBackup();
    scheduleServerSettingsBackup(true);
    // VEILBREAK EDIT END
  }

  /** Updates any set of keys. Offers type safety based on the selection */
  function updateSettings<TKey extends keyof SettingsState>(
    update: Record<TKey, SettingsState[TKey]>,
  ): void {
    const newSettings: SettingsState = {
      ...settings,
      ...update,
    };

    generalSettingsHandler(newSettings);
    storeSettings(newSettings);
  }

  return { settings, updateSettings };
}
