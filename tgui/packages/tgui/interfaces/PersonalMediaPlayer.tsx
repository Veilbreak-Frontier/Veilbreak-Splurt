import { useEffect, useMemo, useRef, useState } from 'react';
import {
  Box,
  Button,
  Flex,
  Input,
  LabeledList,
  NumberInput,
  Section,
  Table,
  Tooltip,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

interface MediaTrack {
  id: string;
  title: string;
  artist: string;
  album: string;
  duration: number;
  needs_metadata: boolean;
  uploaded_by: string;
  play_count: number;
}

interface MediaPlayerData {
  api_url: string;
  api_healthy: boolean;
  uploader_ckey: string;
  playing: boolean;
  speaker_mode: boolean;
  volume: number;
  sound_loops: boolean;
  current_track_id: string | null;
  current_track_title: string | null;
  current_track_artist: string | null;
  current_track_album: string | null;
  current_track_duration: number;
  track_progress: number;
  status_message: string;
  uploading: boolean;
  upload_ack: number;
  upload_session: number;
  pending_metadata_track_id: string | null;
  tracks: MediaTrack[];
}

const formatSeconds = (seconds: number): string => {
  if (!seconds || seconds <= 0) return '0:00';
  const total = Math.floor(seconds);
  const mins = Math.floor(total / 60);
  const secs = total % 60;
  return `${mins}:${secs < 10 ? '0' : ''}${secs}`;
};

const formatDeciseconds = (ds: number): string => {
  if (!ds || ds <= 0) return '0:00';
  return formatSeconds(ds / 10);
};

export const PersonalMediaPlayer = () => {
  const { act, data } = useBackend<MediaPlayerData>();
  const {
    api_url = 'http://localhost:8003',
    api_healthy = false,
    uploader_ckey = 'Unknown',
    playing = false,
    speaker_mode = true,
    volume = 50,
    sound_loops = false,
    current_track_title = null,
    current_track_artist = null,
    current_track_album = null,
    current_track_duration = 0,
    track_progress = 0,
    status_message = '',
    uploading: serverUploading = false,
    upload_ack = -1,
    upload_session = 0,
    pending_metadata_track_id = null,
    tracks = [],
  } = data || {};

  const fileInputRef = useRef<HTMLInputElement | null>(null);
  const ackRef = useRef(upload_ack);
  const ackWaiterRef = useRef<(() => void) | null>(null);
  ackRef.current = upload_ack;
  useEffect(() => {
    if (ackWaiterRef.current) {
      ackWaiterRef.current();
    }
  }, [upload_ack]);

  const sessionRef = useRef(upload_session);
  const sessionWaiterRef = useRef<(() => void) | null>(null);
  sessionRef.current = upload_session;
  useEffect(() => {
    if (sessionWaiterRef.current) {
      sessionWaiterRef.current();
    }
  }, [upload_session]);

  const [uploading, setUploading] = useState(false);
  const [uploadError, setUploadError] = useState('');
  const [localProgress, setLocalProgress] = useState('');
  const [uploadPercent, setUploadPercent] = useState(0);
  const [searchQuery, setSearchQuery] = useState('');

  const [editingTrackId, setEditingTrackId] = useState<string | null>(null);
  const [editTitle, setEditTitle] = useState('');
  const [editArtist, setEditArtist] = useState('');
  const [editAlbum, setEditAlbum] = useState('');

  useEffect(() => {
    if (!pending_metadata_track_id) return;
    const target = tracks.find((t) => t.id === pending_metadata_track_id);
    if (target && editingTrackId !== target.id) {
      setEditingTrackId(target.id);
      setEditTitle(target.title || '');
      setEditArtist(target.artist || '');
      setEditAlbum(target.album || '');
    }
  }, [pending_metadata_track_id, tracks]);

  const progressPercent = useMemo(() => {
    if (current_track_duration <= 0) return 0;
    return Math.min(
      100,
      Math.max(0, (track_progress / current_track_duration) * 100),
    );
  }, [track_progress, current_track_duration]);

  const filteredTracks = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    if (!q) return tracks;
    return tracks.filter(
      (t) =>
        (t.title || '').toLowerCase().includes(q) ||
        (t.artist || '').toLowerCase().includes(q) ||
        (t.album || '').toLowerCase().includes(q),
    );
  }, [tracks, searchQuery]);

  const openEditorForTrack = (track: MediaTrack) => {
    setEditingTrackId(track.id);
    setEditTitle(track.title || '');
    setEditArtist(track.artist || '');
    setEditAlbum(track.album || '');
  };

  const handleSaveMetadata = () => {
    if (!editingTrackId) return;
    act('save_metadata', {
      track_id: editingTrackId,
      title: editTitle,
      artist: editArtist,
      album: editAlbum,
    });
    setEditingTrackId(null);
  };

  const handleFileSelected = async (
    event: React.ChangeEvent<HTMLInputElement>,
  ) => {
    const file = event.target.files?.[0];
    if (!file) return;

    setUploading(true);
    setUploadError('');
    setUploadPercent(5);
    setLocalProgress(`Step 1/3: Reading ${file.name}...`);

    try {
      const dataUrl: string = await new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(String(reader.result || ''));
        reader.onerror = () => reject(new Error('Failed to read selected file.'));
        reader.readAsDataURL(file);
      });
      const base64Data = dataUrl.includes(',') ? dataUrl.split(',')[1] : dataUrl;
      const CHUNK_SIZE = 16384;
      const totalChunks = Math.max(1, Math.ceil(base64Data.length / CHUNK_SIZE));
      const sessionId = Math.floor(Math.random() * 100000000) + 1;

      let startRetries = 0;
      while (sessionRef.current !== sessionId) {
        act('upload_start', {
          filename: file.name,
          total: totalChunks,
          expected_bytes: file.size,
          session: sessionId,
        });
        await new Promise<void>((resolve) => {
          const timer = setTimeout(() => {
            sessionWaiterRef.current = null;
            resolve();
          }, 350);
          sessionWaiterRef.current = () => {
            if (sessionRef.current === sessionId) {
              clearTimeout(timer);
              sessionWaiterRef.current = null;
              resolve();
            }
          };
        });
        if (sessionRef.current === sessionId) {
          break;
        }
        startRetries++;
        if (startRetries > 10) {
          throw new Error('Server did not acknowledge upload_start.');
        }
      }

      for (let i = 0; i < totalChunks; i++) {
        const slice = base64Data.slice(i * CHUNK_SIZE, (i + 1) * CHUNK_SIZE);
        const pct = 10 + Math.round(((i + 1) / totalChunks) * 75);
        setUploadPercent(pct);
        setLocalProgress(
          `Step 2/3: Uploading ${file.name} (${i + 1}/${totalChunks} chunks)...`,
        );
        let retries = 0;
        while (ackRef.current < i) {
          act('upload_chunk', {
            filename: file.name,
            index: i,
            total: totalChunks,
            expected_bytes: file.size,
            chunk: slice,
          });
          await new Promise<void>((resolve) => {
            const timer = setTimeout(() => {
              ackWaiterRef.current = null;
              resolve();
            }, 350);
            ackWaiterRef.current = () => {
              if (ackRef.current >= i) {
                clearTimeout(timer);
                ackWaiterRef.current = null;
                resolve();
              }
            };
          });
          if (ackRef.current < i) {
            retries++;
            if (retries > 12) {
              throw new Error(
                `Upload stalled on chunk ${i + 1}/${totalChunks}. Please try again.`,
              );
            }
          }
        }
      }

      if (ackRef.current < totalChunks - 1) {
        throw new Error('Upload incomplete before finish. Please try again.');
      }

      setUploadPercent(90);
      setLocalProgress(`Step 3/3: Converting ${file.name} to OGG on backend...`);
      act('upload_finish');
    } catch (err: any) {
      setUploadError(
        err?.message || 'Failed to upload audio file.',
      );
      setUploadPercent(0);
    } finally {
      setUploading(false);
      setLocalProgress('');
      if (fileInputRef.current) {
        fileInputRef.current.value = '';
      }
    }
  };

  return (
    <Window
      width={760}
      height={760}
      theme="ntos"
      title="Fenotech Earpod Media Player"
    >
      <Window.Content>
        <Flex direction="column" height="100%">
          <Flex.Item>
            <Section
              title="Now Playing"
              buttons={
                <Flex>
                  <Button
                    icon={api_healthy ? 'check-circle' : 'times-circle'}
                    color={api_healthy ? 'green' : 'red'}
                    content={api_healthy ? 'Audio Backend Online' : 'Backend Offline'}
                    tooltip={`Backend service: ${api_url}`}
                  />
                  <Button
                    icon="sync"
                    onClick={() => act('refresh_library')}
                    tooltip="Sync track list from audio backend"
                  >
                    Refresh
                  </Button>
                </Flex>
              }
            >
              <Box
                bold
                textAlign="center"
                fontSize="16px"
                color={playing ? 'green' : 'gray'}
              >
                {Boolean(playing) && current_track_title
                  ? current_track_title
                  : 'Stopped'}
              </Box>
              {Boolean(playing) && (current_track_artist || current_track_album) && (
                <Box textAlign="center" fontSize="12px" color="label" mt={0.5}>
                  {[current_track_artist, current_track_album]
                    .filter(Boolean)
                    .join(' — ')}
                </Box>
              )}

              {Boolean(playing) && (
                <Flex align="center" mt={1.5}>
                  <Flex.Item grow mr={1}>
                    <Box height="8px" backgroundColor="black" position="relative">
                      <Box
                        position="absolute"
                        height="100%"
                        width={`${progressPercent}%`}
                        backgroundColor="#46b546"
                      />
                    </Box>
                  </Flex.Item>
                  <Flex.Item width="85px" textAlign="right" fontSize="12px">
                    {formatDeciseconds(track_progress)} /{' '}
                    {formatDeciseconds(current_track_duration)}
                  </Flex.Item>
                </Flex>
              )}

              <Flex align="center" justify="space-between" mt={1.5}>
                <Flex.Item>
                  <Button
                    icon="stop"
                    color="red"
                    disabled={!playing}
                    onClick={() => act('stop_playback')}
                  >
                    Stop
                  </Button>
                </Flex.Item>
                <Flex.Item>
                  <Button
                    icon={speaker_mode ? 'volume-up' : 'headphones'}
                    color={speaker_mode ? 'green' : 'blue'}
                    tooltip={
                      speaker_mode
                        ? 'Mobile Speaker Mode: broadcasts spatially around you as you move'
                        : 'Private Earpod Mode: plays only to you'
                    }
                    onClick={() =>
                      act('set_speaker_mode', { speaker_mode: !speaker_mode })
                    }
                  >
                    {speaker_mode ? 'Speaker (Mobile)' : 'Private Earpod'}
                  </Button>
                </Flex.Item>
                <Flex.Item>
                  <Button
                    icon={sound_loops ? 'sync' : 'arrow-right'}
                    color={sound_loops ? 'blue' : 'default'}
                    onClick={() => act('set_loop', { looping: !sound_loops })}
                  >
                    {sound_loops ? 'Looping' : 'Play Once'}
                  </Button>
                </Flex.Item>
                <Flex.Item>
                  <Flex align="center">
                    <Box mr={1}>Volume:</Box>
                    <NumberInput
                      value={volume}
                      minValue={0}
                      maxValue={100}
                      step={5}
                      width="60px"
                      onChange={(val) => act('set_volume', { volume: val })}
                    />
                  </Flex>
                </Flex.Item>
              </Flex>
            </Section>
          </Flex.Item>

          <Flex.Item>
            <Section title="Upload Audio File (WAV, MP3, OGG, FLAC, M4A)">
              <Flex align="center" justify="space-between">
                <Flex.Item grow mr={1}>
                  <input
                    ref={fileInputRef}
                    type="file"
                    accept="audio/*,.wav,.mp3,.ogg,.flac,.m4a,.opus,.aac"
                    disabled={uploading}
                    onChange={handleFileSelected}
                    style={{ width: '100%' }}
                  />
                </Flex.Item>
                <Flex.Item>
                  <Button
                    icon="upload"
                    color="blue"
                    disabled={uploading}
                    onClick={() => fileInputRef.current?.click()}
                  >
                    {uploading ? 'Converting & Uploading...' : 'Choose File'}
                  </Button>
                </Flex.Item>
              </Flex>

              {Boolean(uploading || serverUploading) && (
                <Flex align="center" mt={1}>
                  <Flex.Item grow mr={1}>
                    <Box height="10px" backgroundColor="black" position="relative">
                      <Box
                        position="absolute"
                        height="100%"
                        width={`${serverUploading ? 92 : uploadPercent}%`}
                        backgroundColor={serverUploading ? '#46b546' : '#3b82f6'}
                      />
                    </Box>
                  </Flex.Item>
                  <Flex.Item width="45px" textAlign="right" fontSize="12px" bold>
                    {serverUploading ? '92%' : `${uploadPercent}%`}
                  </Flex.Item>
                </Flex>
              )}
              {Boolean(uploadError) && (
                <Box color="red" mt={1} fontSize="12px">
                  {uploadError}
                </Box>
              )}
              {!uploadError && Boolean(localProgress || status_message) && (
                <Box
                  color={uploading || serverUploading ? 'teal' : 'green'}
                  mt={1}
                  fontSize="12px"
                  bold={Boolean(uploading || serverUploading)}
                >
                  {localProgress || status_message}
                </Box>
              )}
            </Section>
          </Flex.Item>

          {Boolean(editingTrackId) && (
            <Flex.Item>
              <Section
                title="Track Metadata Editor (Missing or Custom Tags)"
                buttons={
                  <Button
                    icon="times"
                    color="transparent"
                    onClick={() => {
                      setEditingTrackId(null);
                      act('dismiss_metadata');
                    }}
                  >
                    Cancel
                  </Button>
                }
              >
                <LabeledList>
                  <LabeledList.Item label="Song Name">
                    <Input
                      fluid
                      placeholder="Enter song title..."
                      value={editTitle}
                      onChange={(val) => setEditTitle(val || '')}
                    />
                  </LabeledList.Item>
                  <LabeledList.Item label="Artist">
                    <Input
                      fluid
                      placeholder="Enter artist name..."
                      value={editArtist}
                      onChange={(val) => setEditArtist(val || '')}
                    />
                  </LabeledList.Item>
                  <LabeledList.Item label="Album">
                    <Input
                      fluid
                      placeholder="Enter album name..."
                      value={editAlbum}
                      onChange={(val) => setEditAlbum(val || '')}
                    />
                  </LabeledList.Item>
                </LabeledList>
                <Flex justify="flex-end" mt={1}>
                  <Button
                    icon="save"
                    color="green"
                    onClick={handleSaveMetadata}
                  >
                    Save Track Metadata
                  </Button>
                </Flex>
              </Section>
            </Flex.Item>
          )}

          <Flex.Item grow basis={0} style={{ overflowY: 'auto' }}>
            <Section
              title={`Music Library (${tracks.length} tracks)`}
              fill
              buttons={
                <Input
                  width="200px"
                  placeholder="Filter title, artist, album..."
                  value={searchQuery}
                  onChange={(val) => setSearchQuery(val || '')}
                />
              }
            >
              <Table>
                <Table.Row header>
                  <Table.Cell>Song Name</Table.Cell>
                  <Table.Cell width="150px">Artist</Table.Cell>
                  <Table.Cell width="140px">Album</Table.Cell>
                  <Table.Cell width="65px">Time</Table.Cell>
                  <Table.Cell width="85px">Actions</Table.Cell>
                </Table.Row>
                {filteredTracks.length === 0 ? (
                  <Table.Row>
                    <Table.Cell colSpan={5} textAlign="center" color="gray">
                      <i>
                        No tracks available. Upload an audio file above to add
                        it to the library.
                      </i>
                    </Table.Cell>
                  </Table.Row>
                ) : (
                  filteredTracks.map((track) => (
                    <Table.Row key={track.id} className="candystripe">
                      <Table.Cell>
                        <Flex align="center">
                          <Box>{track.title || 'Untitled Track'}</Box>
                          {track.needs_metadata && (
                            <Tooltip content="Incomplete metadata — click Edit to fill in Song Name, Artist, or Album">
                              <Box color="orange" ml={0.5} fontSize="11px">
                                [Incomplete]
                              </Box>
                            </Tooltip>
                          )}
                        </Flex>
                      </Table.Cell>
                      <Table.Cell color={track.artist ? 'default' : 'gray'}>
                        {track.artist || 'Unknown Artist'}
                      </Table.Cell>
                      <Table.Cell color={track.album ? 'default' : 'gray'}>
                        {track.album || 'Unknown Album'}
                      </Table.Cell>
                      <Table.Cell>{formatSeconds(track.duration)}</Table.Cell>
                      <Table.Cell>
                        <Button
                          icon="play"
                          color="blue"
                          tooltip="Play track"
                          onClick={() =>
                            act('play_track', { track_id: track.id })
                          }
                        />
                        <Button
                          icon="pen"
                          color={track.needs_metadata ? 'orange' : 'default'}
                          tooltip="Edit song metadata"
                          onClick={() => openEditorForTrack(track)}
                        />
                      </Table.Cell>
                    </Table.Row>
                  ))
                )}
              </Table>
            </Section>
          </Flex.Item>
        </Flex>
      </Window.Content>
    </Window>
  );
};

export default PersonalMediaPlayer;
