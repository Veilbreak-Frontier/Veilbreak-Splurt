import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  Modal,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { CreateBanTab } from './CreateBanTab';
import { EditBanModal } from './EditBanModal';
import { ManageBansTab } from './ManageBansTab';
import type { BanEvent, BanPanelData } from './types';

export function VeilbreakBanPanel() {
  const { act, data } = useBackend<BanPanelData>();
  const {
    active_tab = 'manage',
    db_connected,
    status_message,
    status_is_error,
    pending_edit_id,
    edit_log,
    players = [],
  } = data;

  const [editingEvent, setEditingEvent] = useState<BanEvent | null>(null);

  useEffect(() => {
    if (!pending_edit_id) {
      return;
    }
    for (const player of players) {
      for (const event of player.events) {
        if (event.ban_ids.includes(pending_edit_id)) {
          setEditingEvent(event);
          act('clear_pending_edit');
          return;
        }
      }
    }
  }, [pending_edit_id, players, act]);

  return (
    <Window
      title="Ban Management Panel"
      width={1040}
      height={740}
      theme="admin"
    >
      <Window.Content scrollable>
        <Stack vertical>
          <Stack.Item>
            <Tabs>
              <Tabs.Tab
                icon="list"
                selected={active_tab === 'manage'}
                onClick={() => act('set_tab', { tab: 'manage' })}
              >
                Manage Bans
              </Tabs.Tab>
              <Tabs.Tab
                icon="gavel"
                selected={active_tab === 'create'}
                onClick={() => act('set_tab', { tab: 'create' })}
              >
                Create Ban
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>

          {!db_connected && (
            <Stack.Item>
              <NoticeBox danger>
                Database connection unavailable. Ban operations cannot be
                performed right now.
              </NoticeBox>
            </Stack.Item>
          )}

          {Boolean(status_message) && (
            <Stack.Item>
              {status_is_error ? (
                <NoticeBox danger>
                  <Stack align="center" justify="space-between">
                    <Stack.Item grow>{status_message}</Stack.Item>
                    <Stack.Item>
                      <Button
                        compact
                        icon="times"
                        onClick={() => act('dismiss_status')}
                      />
                    </Stack.Item>
                  </Stack>
                </NoticeBox>
              ) : (
                <NoticeBox success>
                  <Stack align="center" justify="space-between">
                    <Stack.Item grow>{status_message}</Stack.Item>
                    <Stack.Item>
                      <Button
                        compact
                        icon="times"
                        onClick={() => act('dismiss_status')}
                      />
                    </Stack.Item>
                  </Stack>
                </NoticeBox>
              )}
            </Stack.Item>
          )}

          <Stack.Item>
            {active_tab === 'create' ? (
              <CreateBanTab />
            ) : (
              <ManageBansTab onEditEvent={setEditingEvent} />
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>

      {editingEvent && (
        <EditBanModal
          event={editingEvent}
          onClose={() => setEditingEvent(null)}
        />
      )}

      {edit_log && (
        <Modal width="720px" onEscape={() => act('close_edit_log')}>
          <Section
            title="Ban Edit Log"
            buttons={
              <Button icon="times" onClick={() => act('close_edit_log')}>
                Close
              </Button>
            }
          >
            <Box style={{ maxHeight: '65vh', overflowY: 'auto' }}>
              <Stack vertical>
                {edit_log.length === 0 && (
                  <Stack.Item>
                    <Box color="label">No edit history recorded.</Box>
                  </Stack.Item>
                )}
                {edit_log.map((entry, idx) => (
                  <Stack.Item key={idx}>
                    <Box
                      p={0.75}
                      style={{
                        backgroundColor: 'rgba(255, 255, 255, 0.04)',
                        borderRadius: '3px',
                        whiteSpace: 'pre-wrap',
                      }}
                    >
                      <Box fontSize="0.85em" color="label" mb={0.25}>
                        Roles: {entry.roles.join(', ')}
                      </Box>
                      <Box>{entry.text}</Box>
                    </Box>
                  </Stack.Item>
                ))}
              </Stack>
            </Box>
          </Section>
        </Modal>
      )}
    </Window>
  );
}
