import { useEffect, useMemo, useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Input,
  Section,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import type { BanEvent, BanPanelData, PlayerBanGroup } from './types';

type Props = {
  onEditEvent: (event: BanEvent) => void;
};

const STATUS_OPTIONS = [
  { value: 'all', label: 'All' },
  { value: 'active', label: 'Active' },
  { value: 'unbanned', label: 'Unbanned' },
  { value: 'expired', label: 'Expired' },
] as const;

const STATUS_BORDER: Record<BanEvent['status'], string> = {
  active: '#db2828',
  partial: '#f2711c',
  unbanned: '#21ba45',
  expired: '#767676',
};

const STATUS_LABEL: Record<BanEvent['status'], string> = {
  active: 'ACTIVE',
  partial: 'PARTIAL',
  unbanned: 'UNBANNED',
  expired: 'EXPIRED',
};

export function ManageBansTab(props: Props) {
  const { onEditEvent } = props;
  const { act, data } = useBackend<BanPanelData>();
  const { search, players = [], online_players = [] } = data;

  const [keyInput, setKeyInput] = useState(search.key || '');
  const [adminInput, setAdminInput] = useState(search.admin_key || '');
  const [ipInput, setIpInput] = useState(search.ip || '');
  const [cidInput, setCidInput] = useState(search.cid || '');
  const [statusInput, setStatusInput] = useState<string>(
    search.status || 'all',
  );
  const [expandedPlayers, setExpandedPlayers] = useState<
    Record<string, boolean>
  >({});

  useEffect(() => {
    setKeyInput(search.key || '');
    setAdminInput(search.admin_key || '');
    setIpInput(search.ip || '');
    setCidInput(search.cid || '');
    setStatusInput(search.status || 'all');
  }, [search.key, search.admin_key, search.ip, search.cid, search.status]);

  const onlineOptions = useMemo(
    () =>
      online_players.map((player) => ({
        displayText: player.key,
        value: player.key,
      })),
    [online_players],
  );

  const runSearch = (nextStatus?: string) => {
    act('search', {
      key: keyInput,
      admin_key: adminInput,
      ip: ipInput,
      cid: cidInput,
      status: nextStatus ?? statusInput,
    });
  };

  const resetSearch = () => {
    setKeyInput('');
    setAdminInput('');
    setIpInput('');
    setCidInput('');
    setStatusInput('all');
    act('reset_search');
  };

  const hasSpecificFilter = Boolean(
    search.key || search.admin_key || search.ip || search.cid,
  );

  const isPlayerExpanded = (player: PlayerBanGroup, index: number) => {
    if (player.bucket_key in expandedPlayers) {
      return expandedPlayers[player.bucket_key];
    }
    if (players.length === 1) {
      return true;
    }
    if (hasSpecificFilter && index === 0) {
      return true;
    }
    return false;
  };

  const togglePlayer = (bucketKey: string, current: boolean) => {
    setExpandedPlayers((prev) => ({
      ...prev,
      [bucketKey]: !current,
    }));
  };

  const totalPages = Math.max(1, search.total_pages || 1);
  const currentPage = search.page || 0;

  return (
    <Stack vertical>
      <Stack.Item>
        <Section
          title="Search Bans"
          buttons={
            <Stack align="center">
              <Stack.Item>
                <Dropdown
                  width="180px"
                  placeholder="Online player..."
                  options={onlineOptions}
                  selected={null}
                  onSelected={(selectedKey: string) => {
                    setKeyInput(selectedKey);
                    act('search', {
                      key: selectedKey,
                      admin_key: adminInput,
                      ip: ipInput,
                      cid: cidInput,
                      status: statusInput,
                    });
                  }}
                />
              </Stack.Item>
              <Stack.Item>
                <Button icon="undo" onClick={resetSearch}>
                  Reset
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button icon="search" color="good" onClick={() => runSearch()}>
                  Search
                </Button>
              </Stack.Item>
            </Stack>
          }
        >
          <Stack vertical>
            <Stack.Item>
              <Stack align="center">
                <Stack.Item grow>
                  <Input
                    fluid
                    placeholder="Player Key..."
                    value={keyInput}
                    onChange={setKeyInput}
                    onEnter={() => runSearch()}
                  />
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    fluid
                    placeholder="Admin Key..."
                    value={adminInput}
                    onChange={setAdminInput}
                    onEnter={() => runSearch()}
                  />
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    fluid
                    placeholder="IP Address..."
                    value={ipInput}
                    onChange={setIpInput}
                    onEnter={() => runSearch()}
                  />
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    fluid
                    placeholder="Computer ID..."
                    value={cidInput}
                    onChange={setCidInput}
                    onEnter={() => runSearch()}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center" justify="space-between">
                <Stack.Item>
                  <Stack align="center">
                    <Stack.Item>
                      <Box color="label" fontSize="0.9em">
                        Status:
                      </Box>
                    </Stack.Item>
                    {STATUS_OPTIONS.map((opt) => (
                      <Stack.Item key={opt.value}>
                        <Button
                          compact
                          selected={statusInput === opt.value}
                          onClick={() => {
                            setStatusInput(opt.value);
                            runSearch(opt.value);
                          }}
                        >
                          {opt.label}
                        </Button>
                      </Stack.Item>
                    ))}
                  </Stack>
                </Stack.Item>
                <Stack.Item>
                  <Box color="label" fontSize="0.9em">
                    {search.total_events} ban event
                    {search.total_events === 1 ? '' : 's'} matched (page{' '}
                    {currentPage + 1} / {totalPages})
                  </Box>
                </Stack.Item>
              </Stack>
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>

      {totalPages > 1 && (
        <Stack.Item>
          <Stack align="center" justify="center">
            <Stack.Item>
              <Button
                icon="chevron-left"
                disabled={currentPage <= 0}
                onClick={() => act('change_page', { page: currentPage - 1 })}
              >
                Prev
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Box px={1}>
                Page {currentPage + 1} of {totalPages}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="chevron-right"
                disabled={currentPage + 1 >= totalPages}
                onClick={() => act('change_page', { page: currentPage + 1 })}
              >
                Next
              </Button>
            </Stack.Item>
          </Stack>
        </Stack.Item>
      )}

      {players.length === 0 && (
        <Stack.Item>
          <Section>
            <Box textAlign="center" color="label" py={2}>
              No matching ban records found.
            </Box>
          </Section>
        </Stack.Item>
      )}

      {players.map((player, idx) => {
        const open = isPlayerExpanded(player, idx);
        const displayName =
          player.key || `${player.ip || 'No IP'} / ${player.cid || 'No CID'}`;

        return (
          <Stack.Item key={player.bucket_key}>
            <Section
              title={
                <Stack align="center">
                  <Stack.Item>
                    <Button
                      compact
                      icon={open ? 'chevron-down' : 'chevron-right'}
                      onClick={() => togglePlayer(player.bucket_key, open)}
                    >
                      {displayName}
                    </Button>
                  </Stack.Item>
                  {(player.ip || player.cid) && Boolean(player.key) && (
                    <Stack.Item>
                      <Box fontSize="0.85em" color="label">
                        ({player.ip || 'No IP'} / {player.cid || 'No CID'})
                      </Box>
                    </Stack.Item>
                  )}
                  {Boolean(player.has_active_server_ban) && (
                    <Stack.Item>
                      <Box
                        px={0.75}
                        py={0.2}
                        fontSize="0.8em"
                        bold
                        style={{
                          backgroundColor: '#db2828',
                          borderRadius: '3px',
                        }}
                      >
                        SERVER BANNED
                      </Box>
                    </Stack.Item>
                  )}
                  <Stack.Item>
                    <Box
                      px={0.75}
                      py={0.2}
                      fontSize="0.8em"
                      style={{
                        backgroundColor:
                          player.active_events > 0
                            ? 'rgba(219, 40, 40, 0.25)'
                            : 'rgba(255, 255, 255, 0.08)',
                        borderRadius: '3px',
                      }}
                    >
                      {player.active_events}/{player.total_events} active ban
                      {player.total_events === 1 ? '' : 's'} (
                      {player.active_roles} active role
                      {player.active_roles === 1 ? '' : 's'})
                    </Box>
                  </Stack.Item>
                </Stack>
              }
              buttons={
                <Stack align="center">
                  <Stack.Item>
                    <Button
                      compact
                      icon="gavel"
                      onClick={() =>
                        act('quick_ban_player', {
                          key: player.key,
                          ip: player.ip,
                          cid: player.cid,
                        })
                      }
                    >
                      Ban Player
                    </Button>
                  </Stack.Item>
                  {player.active_ban_ids.length > 0 && (
                    <Stack.Item>
                      <Button.Confirm
                        compact
                        icon="unlock"
                        color="good"
                        confirmContent={`Unban All (${player.active_ban_ids.length})?`}
                        confirmColor="good"
                        onClick={() =>
                          act('unban_ids', {
                            ban_ids: player.active_ban_ids,
                          })
                        }
                      >
                        Unban All Active ({player.active_ban_ids.length})
                      </Button.Confirm>
                    </Stack.Item>
                  )}
                </Stack>
              }
            >
              {open && (
                <Stack vertical>
                  {player.events.map((event) => (
                    <Stack.Item key={event.event_key}>
                      <BanEventCard event={event} onEdit={onEditEvent} />
                    </Stack.Item>
                  ))}
                </Stack>
              )}
            </Section>
          </Stack.Item>
        );
      })}
    </Stack>
  );
}

type CardProps = {
  event: BanEvent;
  onEdit: (event: BanEvent) => void;
};

function BanEventCard(props: CardProps) {
  const { event, onEdit } = props;
  const { act } = useBackend<BanPanelData>();

  const isServerBan = Boolean(event.is_server_ban);
  const borderColor = STATUS_BORDER[event.status];

  return (
    <Box
      p={1}
      style={{
        borderLeft: `4px solid ${borderColor}`,
        backgroundColor: 'rgba(0, 0, 0, 0.28)',
        borderRadius: '4px',
      }}
    >
      <Stack vertical>
        <Stack.Item>
          <Stack align="center" justify="space-between">
            <Stack.Item grow>
              <Stack align="center" wrap>
                <Stack.Item>
                  <Box
                    px={0.75}
                    py={0.2}
                    fontSize="0.8em"
                    bold
                    style={{
                      backgroundColor: borderColor,
                      borderRadius: '3px',
                    }}
                  >
                    {STATUS_LABEL[event.status]}
                  </Box>
                </Stack.Item>
                <Stack.Item>
                  <Box bold>
                    {isServerBan
                      ? 'Server Ban'
                      : `Role Ban (${event.active_count}/${event.total_count} active)`}
                  </Box>
                </Stack.Item>
                <Stack.Item>
                  <Box
                    px={0.6}
                    py={0.15}
                    fontSize="0.8em"
                    style={{
                      backgroundColor: event.global_ban
                        ? 'rgba(33, 133, 208, 0.35)'
                        : 'rgba(118, 118, 118, 0.35)',
                      borderRadius: '3px',
                    }}
                  >
                    {event.global_ban
                      ? 'Global'
                      : `Local (${event.server_name})`}
                  </Box>
                </Stack.Item>
                {Boolean(event.applies_to_admins) && (
                  <Stack.Item>
                    <Box
                      px={0.6}
                      py={0.15}
                      fontSize="0.8em"
                      bold
                      style={{
                        backgroundColor: '#a333c8',
                        borderRadius: '3px',
                      }}
                    >
                      ADMIN BAN
                    </Box>
                  </Stack.Item>
                )}
                {event.department_summaries.map((summary) => (
                  <Stack.Item key={summary.name}>
                    <Box
                      px={0.6}
                      py={0.15}
                      fontSize="0.8em"
                      style={{
                        border: `1px solid ${summary.color}`,
                        backgroundColor: 'rgba(255, 255, 255, 0.06)',
                        borderRadius: '3px',
                      }}
                    >
                      {summary.name} ({summary.count}/{summary.total})
                    </Box>
                  </Stack.Item>
                ))}
              </Stack>
            </Stack.Item>

            <Stack.Item>
              <Stack align="center">
                <Stack.Item>
                  <Button compact icon="edit" onClick={() => onEdit(event)}>
                    {isServerBan ? 'Edit' : 'Edit / Roles'}
                  </Button>
                </Stack.Item>
                {event.active_ban_ids.length > 0 && (
                  <Stack.Item>
                    <Button.Confirm
                      compact
                      icon="unlock"
                      color="good"
                      confirmContent="Confirm?"
                      confirmColor="good"
                      onClick={() =>
                        act('unban_ids', { ban_ids: event.active_ban_ids })
                      }
                    >
                      {event.active_ban_ids.length > 1
                        ? `Unban All (${event.active_ban_ids.length})`
                        : 'Unban'}
                    </Button.Confirm>
                  </Stack.Item>
                )}
                {event.unbanned_ban_ids.length > 0 && (
                  <Stack.Item>
                    <Button.Confirm
                      compact
                      icon="gavel"
                      color="bad"
                      confirmContent="Confirm?"
                      confirmColor="bad"
                      onClick={() =>
                        act('reban_ids', { ban_ids: event.unbanned_ban_ids })
                      }
                    >
                      {event.unbanned_ban_ids.length > 1
                        ? `Reban All (${event.unbanned_ban_ids.length})`
                        : 'Reban'}
                    </Button.Confirm>
                  </Stack.Item>
                )}
                {Boolean(event.has_edits) && (
                  <Stack.Item>
                    <Button
                      compact
                      icon="history"
                      onClick={() =>
                        act('view_edit_log', { ban_ids: event.ban_ids })
                      }
                    >
                      Edit Log
                    </Button>
                  </Stack.Item>
                )}
              </Stack>
            </Stack.Item>
          </Stack>
        </Stack.Item>

        <Stack.Item>
          <Box fontSize="0.9em" color="label">
            By <b>{event.admin_key}</b> on <b>{event.bantime}</b>
            {event.round_id ? ` (Round #${event.round_id})` : ''} • Duration:{' '}
            <b>{event.duration_text}</b>
            {event.expiration_time
              ? ` • ${event.expired ? 'Expired' : 'Expires'} on ${event.expiration_time}`
              : ''}
          </Box>
        </Stack.Item>

        <Stack.Item>
          <Box
            p={0.75}
            style={{
              backgroundColor: 'rgba(255, 255, 255, 0.04)',
              borderRadius: '3px',
              whiteSpace: 'pre-wrap',
            }}
          >
            {event.reason}
          </Box>
        </Stack.Item>

        {!isServerBan && (
          <Stack.Item>
            <Box style={{ display: 'flex', flexWrap: 'wrap', gap: '4px' }}>
              {event.roles.map((roleEntry) => {
                const isUnbanned = Boolean(roleEntry.unbanned);
                const isExpired = Boolean(roleEntry.expired);
                const chipBorder = isUnbanned
                  ? '#21ba45'
                  : isExpired
                    ? '#767676'
                    : roleEntry.color;

                const tooltip = isUnbanned
                  ? `Unbanned by ${roleEntry.unbanned_by} on ${roleEntry.unbanned_datetime}${roleEntry.unbanned_round_id ? ` (Round #${roleEntry.unbanned_round_id})` : ''}`
                  : isExpired
                    ? `Expired on ${event.expiration_time}`
                    : `${roleEntry.department} (Active)`;

                return (
                  <Box
                    key={roleEntry.id}
                    px={0.6}
                    py={0.25}
                    style={{
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '5px',
                      border: `1px solid ${chipBorder}`,
                      borderLeft: `3px solid ${chipBorder}`,
                      borderRadius: '3px',
                      backgroundColor: isUnbanned
                        ? 'rgba(33, 186, 69, 0.12)'
                        : isExpired
                          ? 'rgba(118, 118, 118, 0.15)'
                          : 'rgba(219, 40, 40, 0.14)',
                    }}
                  >
                    <Box
                      fontSize="0.9em"
                      color={isUnbanned || isExpired ? 'label' : undefined}
                      style={{
                        textDecoration: isUnbanned ? 'line-through' : 'none',
                      }}
                    >
                      {roleEntry.role}
                    </Box>
                    {!isUnbanned && !isExpired && (
                      <Button.Confirm
                        compact
                        icon="times"
                        color="transparent"
                        confirmContent="Unban"
                        confirmColor="good"
                        tooltip={`Unban ${roleEntry.role} (${tooltip})`}
                        onClick={() =>
                          act('unban_ids', { ban_ids: [roleEntry.id] })
                        }
                      />
                    )}
                    {isUnbanned && (
                      <Button.Confirm
                        compact
                        icon="undo"
                        color="transparent"
                        confirmContent="Reban"
                        confirmColor="bad"
                        tooltip={`${tooltip} — Click to reban`}
                        onClick={() =>
                          act('reban_ids', { ban_ids: [roleEntry.id] })
                        }
                      />
                    )}
                  </Box>
                );
              })}
            </Box>
          </Stack.Item>
        )}
      </Stack>
    </Box>
  );
}
