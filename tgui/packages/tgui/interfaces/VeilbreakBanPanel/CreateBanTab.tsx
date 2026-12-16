import { useEffect, useMemo, useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Input,
  NumberInput,
  Section,
  Stack,
  TextArea,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import { RolePicker } from './RolePicker';
import type { BanPanelData } from './types';

const SEVERITIES = ['None', 'Minor', 'Medium', 'High'] as const;

const DURATION_PRESETS = [
  { label: '1h', duration: 1, interval: 'HOUR' },
  { label: '1d', duration: 1, interval: 'DAY' },
  { label: '3d', duration: 3, interval: 'DAY' },
  { label: '1w', duration: 1, interval: 'WEEK' },
  { label: '1mo', duration: 1, interval: 'MONTH' },
] as const;

export function CreateBanTab() {
  const { act, data } = useBackend<BanPanelData>();
  const {
    draft,
    draft_nonce,
    role_categories = [],
    intervals = [],
    max_reason_length = 600,
    online_players = [],
  } = data;

  const [keyCheck, setKeyCheck] = useState(Boolean(draft.key));
  const [playerKey, setPlayerKey] = useState(draft.key || '');
  const [ipCheck, setIpCheck] = useState(draft.duration === null);
  const [playerIp, setPlayerIp] = useState(draft.ip || '');
  const [cidCheck, setCidCheck] = useState(true);
  const [playerCid, setPlayerCid] = useState(draft.cid || '');
  const [useLastConn, setUseLastConn] = useState(
    (draft.duration === null && !draft.ip) || !draft.cid,
  );
  const [appliesToAdmins, setAppliesToAdmins] = useState(
    Boolean(draft.applies_to_admins),
  );

  const [permanent, setPermanent] = useState(draft.duration === null);
  const [duration, setDuration] = useState<number>(draft.duration ?? 1440);
  const [interval, setInterval] = useState('MINUTE');
  const [banType, setBanType] = useState<'server' | 'role'>(
    draft.role === 'Server' ? 'server' : 'role',
  );
  const [severity, setSeverity] = useState<string>('');
  const [globalBan, setGlobalBan] = useState(Boolean(draft.global_ban));
  const [reason, setReason] = useState(draft.reason || '');
  const [selectedRoles, setSelectedRoles] = useState<string[]>(
    draft.role && draft.role !== 'Server' ? [draft.role] : [],
  );

  useEffect(() => {
    setKeyCheck(Boolean(draft.key));
    setPlayerKey(draft.key || '');
    setIpCheck(draft.duration === null);
    setPlayerIp(draft.ip || '');
    setCidCheck(true);
    setPlayerCid(draft.cid || '');
    setUseLastConn((draft.duration === null && !draft.ip) || !draft.cid);
    setAppliesToAdmins(Boolean(draft.applies_to_admins));
    setPermanent(draft.duration === null);
    setDuration(draft.duration ?? 1440);
    setInterval('MINUTE');
    setBanType(draft.role === 'Server' ? 'server' : 'role');
    setGlobalBan(Boolean(draft.global_ban));
    setReason(draft.reason || '');
    if (draft.role && draft.role !== 'Server') {
      setSelectedRoles([draft.role]);
    } else {
      setSelectedRoles([]);
    }
  }, [draft_nonce, draft]);

  const onlineOptions = useMemo(
    () =>
      online_players.map((player) => ({
        displayText: player.key,
        value: player.ckey,
      })),
    [online_players],
  );

  const handleSelectOnline = (ckeyValue: string) => {
    const match = online_players.find((player) => player.ckey === ckeyValue);
    if (!match) {
      return;
    }
    setKeyCheck(true);
    setPlayerKey(match.key);
    setPlayerIp(match.ip);
    setPlayerCid(match.cid);
    setUseLastConn(false);
    act('lookup_player', {
      key: match.key,
      ip: match.ip,
      cid: match.cid,
    });
  };

  const targetSummary =
    (keyCheck && playerKey) ||
    (ipCheck && playerIp) ||
    (cidCheck && playerCid) ||
    'unspecified target';

  const durationSummary = permanent
    ? 'permanently'
    : `for ${duration} ${interval.toLowerCase()}${duration === 1 ? '' : 's'}`;

  const scopeSummary =
    banType === 'server'
      ? 'from the server'
      : `from ${selectedRoles.length} role${selectedRoles.length === 1 ? '' : 's'}`;

  const submitBan = () => {
    act('create_ban', {
      key_check: keyCheck,
      player_key: playerKey,
      ip_check: ipCheck,
      player_ip: playerIp,
      cid_check: cidCheck,
      player_cid: playerCid,
      use_last_connection: useLastConn,
      applies_to_admins: appliesToAdmins,
      global_ban: globalBan,
      permanent,
      duration,
      interval,
      ban_type: banType,
      severity,
      reason,
      roles: selectedRoles,
    });
  };

  return (
    <Stack vertical>
      <Stack.Item>
        <Section
          title="Target Player"
          buttons={
            <Stack align="center">
              <Stack.Item>
                <Dropdown
                  width="200px"
                  placeholder="Pick online player..."
                  options={onlineOptions}
                  selected={null}
                  onSelected={handleSelectOnline}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="search"
                  disabled={!playerKey.trim()}
                  tooltip="Lookup IP/CID and currently banned roles for this key"
                  onClick={() =>
                    act('lookup_player', {
                      key: playerKey,
                      ip: playerIp,
                      cid: playerCid,
                    })
                  }
                >
                  Lookup Key
                </Button>
              </Stack.Item>
            </Stack>
          }
        >
          <Stack vertical>
            <Stack.Item>
              <Stack align="center">
                <Stack.Item>
                  <Button.Checkbox
                    checked={keyCheck}
                    onClick={() => setKeyCheck(!keyCheck)}
                  >
                    Key
                  </Button.Checkbox>
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    fluid
                    placeholder="Player key or ckey..."
                    value={playerKey}
                    onChange={(value) => {
                      setPlayerKey(value);
                      if (value && !keyCheck) {
                        setKeyCheck(true);
                      }
                    }}
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button.Checkbox
                    checked={ipCheck}
                    onClick={() => setIpCheck(!ipCheck)}
                  >
                    IP
                  </Button.Checkbox>
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    fluid
                    disabled={useLastConn}
                    placeholder={
                      useLastConn ? 'Using last connection IP' : 'IP address...'
                    }
                    value={playerIp}
                    onChange={(value) => {
                      setPlayerIp(value);
                      if (value && !ipCheck) {
                        setIpCheck(true);
                      }
                    }}
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button.Checkbox
                    checked={cidCheck}
                    onClick={() => setCidCheck(!cidCheck)}
                  >
                    CID
                  </Button.Checkbox>
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    fluid
                    disabled={useLastConn}
                    placeholder={
                      useLastConn
                        ? 'Using last connection CID'
                        : 'Computer ID...'
                    }
                    value={playerCid}
                    onChange={(value) => {
                      setPlayerCid(value);
                      if (value && !cidCheck) {
                        setCidCheck(true);
                      }
                    }}
                  />
                </Stack.Item>
              </Stack>
            </Stack.Item>
            <Stack.Item>
              <Stack align="center">
                <Stack.Item>
                  <Button.Checkbox
                    checked={useLastConn}
                    onClick={() => setUseLastConn(!useLastConn)}
                  >
                    Use IP and CID from last connection of key
                  </Button.Checkbox>
                </Stack.Item>
                <Stack.Item>
                  <Button.Checkbox
                    checked={appliesToAdmins}
                    color={appliesToAdmins ? 'bad' : undefined}
                    onClick={() => setAppliesToAdmins(!appliesToAdmins)}
                  >
                    Applies to Admins
                  </Button.Checkbox>
                </Stack.Item>
                {draft.banned_roles.length > 0 && (
                  <Stack.Item>
                    <Box color="average" fontSize="0.9em">
                      * {draft.banned_roles.length} active role ban(s) found on{' '}
                      {draft.key}
                    </Box>
                  </Stack.Item>
                )}
              </Stack>
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>

      <Stack.Item>
        <Stack align="stretch">
          <Stack.Item grow={2}>
            <Section title="Duration" fill>
              <Stack vertical>
                <Stack.Item>
                  <Stack align="center">
                    <Stack.Item>
                      <Button
                        selected={permanent}
                        color={permanent ? 'bad' : undefined}
                        onClick={() => setPermanent(true)}
                      >
                        Permanent
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        selected={!permanent}
                        onClick={() => setPermanent(false)}
                      >
                        Temporary
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <NumberInput
                        width="85px"
                        minValue={1}
                        maxValue={999999}
                        step={1}
                        disabled={permanent}
                        value={duration}
                        onChange={(value) => setDuration(value)}
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Dropdown
                        width="110px"
                        disabled={permanent}
                        options={intervals}
                        selected={interval}
                        onSelected={setInterval}
                      />
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
                <Stack.Item>
                  <Stack align="center">
                    <Stack.Item>
                      <Box color="label" fontSize="0.85em">
                        Presets:
                      </Box>
                    </Stack.Item>
                    {DURATION_PRESETS.map((preset) => (
                      <Stack.Item key={preset.label}>
                        <Button
                          compact
                          selected={
                            !permanent &&
                            duration === preset.duration &&
                            interval === preset.interval
                          }
                          onClick={() => {
                            setPermanent(false);
                            setDuration(preset.duration);
                            setInterval(preset.interval);
                          }}
                        >
                          {preset.label}
                        </Button>
                      </Stack.Item>
                    ))}
                    <Stack.Item>
                      <Button
                        compact
                        selected={permanent}
                        onClick={() => setPermanent(true)}
                      >
                        Perma
                      </Button>
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>

          <Stack.Item grow>
            <Section title="Ban Type & Scope" fill>
              <Stack vertical>
                <Stack.Item>
                  <Stack>
                    <Stack.Item grow>
                      <Button
                        fluid
                        selected={banType === 'role'}
                        onClick={() => setBanType('role')}
                      >
                        Role Ban
                      </Button>
                    </Stack.Item>
                    <Stack.Item grow>
                      <Button
                        fluid
                        selected={banType === 'server'}
                        color={banType === 'server' ? 'bad' : undefined}
                        onClick={() => setBanType('server')}
                      >
                        Server Ban
                      </Button>
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
                <Stack.Item>
                  <Stack>
                    <Stack.Item grow>
                      <Button
                        fluid
                        selected={globalBan}
                        onClick={() => setGlobalBan(true)}
                      >
                        Global
                      </Button>
                    </Stack.Item>
                    <Stack.Item grow>
                      <Button
                        fluid
                        selected={!globalBan}
                        onClick={() => setGlobalBan(false)}
                      >
                        Local
                      </Button>
                    </Stack.Item>
                  </Stack>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>

          <Stack.Item grow>
            <Section title="Note Severity" fill>
              <Box
                style={{
                  display: 'grid',
                  gridTemplateColumns: '1fr 1fr',
                  gap: '4px',
                }}
              >
                {SEVERITIES.map((sev) => (
                  <Button
                    key={sev}
                    fluid
                    selected={severity === sev}
                    onClick={() => setSeverity(sev)}
                  >
                    {sev}
                  </Button>
                ))}
              </Box>
            </Section>
          </Stack.Item>
        </Stack>
      </Stack.Item>

      <Stack.Item>
        <Section
          title="Reason"
          buttons={
            <Box
              fontSize="0.9em"
              color={
                reason.length > max_reason_length
                  ? 'bad'
                  : reason.length > max_reason_length * 0.85
                    ? 'average'
                    : 'label'
              }
            >
              {reason.length} / {max_reason_length}
            </Box>
          }
        >
          <TextArea
            fluid
            height="75px"
            maxLength={max_reason_length}
            placeholder="Enter ban reason..."
            value={reason}
            onChange={setReason}
          />
        </Section>
      </Stack.Item>

      {banType === 'role' && (
        <Stack.Item>
          <RolePicker
            categories={role_categories}
            selectedRoles={selectedRoles}
            onChange={setSelectedRoles}
            alreadyBannedRoles={draft.banned_roles}
          />
        </Stack.Item>
      )}

      <Stack.Item>
        <Section>
          <Stack align="center" justify="space-between">
            <Stack.Item grow>
              <Box color="label">
                Summary: Banning <b>{targetSummary}</b>{' '}
                {globalBan ? '(Global)' : '(Local)'} {scopeSummary}{' '}
                {durationSummary}
                {appliesToAdmins ? ' [APPLIES TO ADMINS]' : ''}.
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Button.Confirm
                icon="gavel"
                color="bad"
                confirmContent="Confirm Ban"
                confirmColor="bad"
                onClick={submitBan}
              >
                Submit Ban
              </Button.Confirm>
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>
    </Stack>
  );
}
