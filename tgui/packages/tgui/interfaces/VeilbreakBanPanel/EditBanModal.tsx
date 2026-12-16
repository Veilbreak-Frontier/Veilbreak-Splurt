import { useMemo, useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Input,
  Modal,
  NumberInput,
  Section,
  Stack,
  TextArea,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import { RolePicker } from './RolePicker';
import type { BanEvent, BanPanelData } from './types';

type Props = {
  event: BanEvent;
  onClose: () => void;
};

export function EditBanModal(props: Props) {
  const { event, onClose } = props;
  const { act, data } = useBackend<BanPanelData>();
  const {
    intervals = [],
    max_reason_length = 600,
    role_categories = [],
  } = data;

  const isServerBan = Boolean(event.is_server_ban);

  const initialActiveRoles = useMemo(
    () =>
      event.roles
        .filter((role) => !role.unbanned && role.role !== 'Server')
        .map((role) => role.role),
    [event.roles],
  );

  const originallyUnbannedRoles = useMemo(
    () =>
      event.roles
        .filter((role) => Boolean(role.unbanned) && role.role !== 'Server')
        .map((role) => role.role),
    [event.roles],
  );

  const [keyCheck, setKeyCheck] = useState(Boolean(event.key || event.ckey));
  const [playerKey, setPlayerKey] = useState(event.key || event.ckey || '');
  const [ipCheck, setIpCheck] = useState(Boolean(event.ip));
  const [playerIp, setPlayerIp] = useState(event.ip || '');
  const [cidCheck, setCidCheck] = useState(Boolean(event.cid));
  const [playerCid, setPlayerCid] = useState(event.cid || '');
  const [useLastConn, setUseLastConn] = useState(false);

  const [appliesToAdmins, setAppliesToAdmins] = useState(
    Boolean(event.applies_to_admins),
  );
  const [globalBan, setGlobalBan] = useState(Boolean(event.global_ban));

  const [durationChanged, setDurationChanged] = useState(false);
  const [permanent, setPermanent] = useState(!event.expiration_time);
  const [duration, setDuration] = useState<number>(
    event.duration_minutes && event.duration_minutes > 0
      ? event.duration_minutes
      : 1440,
  );
  const [interval, setInterval] = useState('MINUTE');
  const [reason, setReason] = useState(event.reason || '');
  const [selectedRoles, setSelectedRoles] =
    useState<string[]>(initialActiveRoles);

  const roleDiff = useMemo(() => {
    const initialSet = new Set(initialActiveRoles);
    const currentSet = new Set(selectedRoles);
    let added = 0;
    let removed = 0;
    for (const r of currentSet) {
      if (!initialSet.has(r)) {
        added++;
      }
    }
    for (const r of initialSet) {
      if (!currentSet.has(r)) {
        removed++;
      }
    }
    return { added, removed, changed: added > 0 || removed > 0 };
  }, [initialActiveRoles, selectedRoles]);

  const handleSave = () => {
    act('edit_ban_group', {
      ban_ids: event.ban_ids,
      key_check: keyCheck,
      player_key: playerKey,
      ip_check: ipCheck,
      player_ip: playerIp,
      cid_check: cidCheck,
      player_cid: playerCid,
      use_last_connection: useLastConn,
      applies_to_admins: appliesToAdmins,
      global_ban: globalBan,
      duration_changed: durationChanged,
      permanent,
      duration,
      interval,
      reason,
      roles_changed: !isServerBan && roleDiff.changed,
      roles: selectedRoles,
    });
    onClose();
  };

  return (
    <Modal width="860px" onEscape={onClose}>
      <Section
        title={`Edit ${isServerBan ? 'Server Ban' : `Ban Event (${event.total_count} role${event.total_count === 1 ? '' : 's'})`} — ${event.key || event.ip || event.cid}`}
        buttons={
          <Button icon="times" onClick={onClose}>
            Close
          </Button>
        }
      >
        <Box style={{ maxHeight: '78vh', overflowY: 'auto' }} pr={0.5}>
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
                    Use IP/CID from last connection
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
                <Stack.Item>
                  <Button
                    selected={globalBan}
                    onClick={() => setGlobalBan(true)}
                  >
                    Global
                  </Button>
                </Stack.Item>
                <Stack.Item>
                  <Button
                    selected={!globalBan}
                    onClick={() => setGlobalBan(false)}
                  >
                    Local
                  </Button>
                </Stack.Item>
              </Stack>
            </Stack.Item>

            <Stack.Item>
              <Section
                title="Duration"
                buttons={
                  <Button.Checkbox
                    checked={durationChanged}
                    onClick={() => setDurationChanged(!durationChanged)}
                  >
                    Change Duration
                  </Button.Checkbox>
                }
              >
                {!durationChanged ? (
                  <Box color="label">
                    Current duration: <b>{event.duration_text}</b>
                    {event.expiration_time
                      ? ` (expires ${event.expiration_time})`
                      : ''}
                    . Tick "Change Duration" to modify.
                  </Box>
                ) : (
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
                )}
              </Section>
            </Stack.Item>

            <Stack.Item>
              <Section
                title="Reason"
                buttons={
                  <Box fontSize="0.9em" color="label">
                    {reason.length} / {max_reason_length}
                  </Box>
                }
              >
                <TextArea
                  fluid
                  height="65px"
                  maxLength={max_reason_length}
                  value={reason}
                  onChange={setReason}
                />
              </Section>
            </Stack.Item>

            {!isServerBan && (
              <Stack.Item>
                <Stack align="center" mb={0.5}>
                  <Stack.Item>
                    <Box color="label" fontSize="0.9em">
                      Toggle roles to add or remove them from this ban event:
                    </Box>
                  </Stack.Item>
                  {roleDiff.changed && (
                    <Stack.Item>
                      <Box color="average" fontSize="0.9em" bold>
                        ({roleDiff.added > 0 ? `+${roleDiff.added} added` : ''}
                        {roleDiff.added > 0 && roleDiff.removed > 0 ? ', ' : ''}
                        {roleDiff.removed > 0
                          ? `-${roleDiff.removed} removed`
                          : ''}
                        )
                      </Box>
                    </Stack.Item>
                  )}
                </Stack>
                <RolePicker
                  categories={role_categories}
                  selectedRoles={selectedRoles}
                  onChange={setSelectedRoles}
                  originallyUnbannedRoles={originallyUnbannedRoles}
                  maxHeight="250px"
                />
              </Stack.Item>
            )}

            <Stack.Item>
              <Stack justify="flex-end">
                <Stack.Item>
                  <Button onClick={onClose}>Cancel</Button>
                </Stack.Item>
                <Stack.Item>
                  <Button icon="save" color="good" onClick={handleSave}>
                    Save Changes
                  </Button>
                </Stack.Item>
              </Stack>
            </Stack.Item>
          </Stack>
        </Box>
      </Section>
    </Modal>
  );
}
