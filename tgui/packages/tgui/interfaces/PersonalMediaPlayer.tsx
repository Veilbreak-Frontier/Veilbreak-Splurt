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
  public_api_url?: string;
  api_healthy: boolean;
  uploader_ckey: string;
  is_admin?: boolean;
  is_admin_console?: boolean;
  auto_open_upload?: boolean;
  announce_track?: boolean;
  playing: boolean;
  speaker_mode: boolean;
  volume: number;
  playback_mode: number;
  current_track_id: string | null;
  current_track_title: string | null;
  current_track_artist: string | null;
  current_track_album: string | null;
  current_track_duration: number;
  track_progress: number;
  status_message: string;
  uploading: boolean;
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
    api_url = 'http://127.0.0.1:8003',
    public_api_url = 'https://veilbreak-frontier.net/earpod',
    api_healthy = false,
    uploader_ckey = 'Unknown',
    is_admin = false,
    is_admin_console = false,
    auto_open_upload = false,
    announce_track = true,
    playing = false,
    speaker_mode = true,
    volume = 50,
    playback_mode = 0,
    current_track_title = null,
    current_track_artist = null,
    current_track_album = null,
    current_track_duration = 0,
    track_progress = 0,
    status_message = '',
    uploading: serverUploading = false,
    pending_metadata_track_id = null,
    tracks = [],
  } = data || {};

  const fileInputRef = useRef<HTMLInputElement | null>(null);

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
    if (auto_open_upload && fileInputRef.current) {
      fileInputRef.current.click();
    }
  }, [auto_open_upload]);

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

  const [liveOffsetDs, setLiveOffsetDs] = useState(0);
  useEffect(() => {
    setLiveOffsetDs(0);
    if (!playing || current_track_duration <= 0) return;
    const timer = setInterval(() => {
      setLiveOffsetDs((prev) => prev + 10);
    }, 1000);
    return () => clearInterval(timer);
  }, [playing, track_progress, current_track_duration]);

  const smoothProgress = useMemo(() => {
    if (!playing || current_track_duration <= 0) return 0;
    const raw = track_progress + liveOffsetDs;
    return playback_mode === 1
      ? raw % current_track_duration
      : Math.min(current_track_duration, raw);
  }, [playing, track_progress, liveOffsetDs, current_track_duration, playback_mode]);

  const progressPercent = useMemo(() => {
    if (current_track_duration <= 0) return 0;
    return Math.min(
      100,
      Math.max(0, (smoothProgress / current_track_duration) * 100),
    );
  }, [smoothProgress, current_track_duration]);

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
    if (file.size > 35 * 1024 * 1024) {
      setUploadError('File exceeds the 35 MB maximum upload limit.');
      if (fileInputRef.current) fileInputRef.current.value = '';
      return;
    }

    const uploadBase = (
      public_api_url || 'https://veilbreak-frontier.net/earpod'
    ).replace(/\/+$/, '');

    setUploading(true);
    setUploadError('');
    setUploadPercent(30);
    setLocalProgress(
      `Uploading ${file.name} (${(file.size / (1024 * 1024)).toFixed(1)} MB) to audio library...`,
    );

    try {
      const formData = new FormData();
      formData.append('file', file);
      formData.append('uploaded_by', uploader_ckey || 'Unknown');

      setUploadPercent(65);
      const response = await fetch(`${uploadBase}/upload`, {
        method: 'POST',
        body: formData,
      });

      const result = await response.json().catch(() => ({}));
      if (!response.ok) {
        throw new Error(
          result?.detail || `Upload failed (HTTP ${response.status}).`,
        );
      }

      setUploadPercent(100);
      act('upload_complete', {
        track_id: result?.track?.id || '',
        needs_metadata: result?.needs_metadata ? 1 : 0,
      });
    } catch (err: any) {
      setUploadError(
        err?.message || 'Failed to upload audio file to backend.',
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
      title={is_admin_console ? "Admin Library Audio Broadcast" : "Fenotech Earpod Media Player"}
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
                    content={api_healthy ? 'Audio Library Online' : 'Backend Offline'}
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
                    {formatDeciseconds(smoothProgress)} /{' '}
                    {formatDeciseconds(current_track_duration)}
                  </Flex.Item>
                </Flex>
              )}

              <Flex align="center" justify="space-between" mt={1.5}>
                <Flex.Item>
                  <Button
                    icon="step-backward"
                    disabled={tracks.length === 0}
                    tooltip="Previous track"
                    onClick={() => act('prev_track')}
                  />
                  <Button
                    icon="stop"
                    color="red"
                    disabled={!playing}
                    onClick={() => act('stop_playback')}
                  >
                    Stop
                  </Button>
                  <Button
                    icon="step-forward"
                    disabled={tracks.length === 0}
                    tooltip="Next track"
                    onClick={() => act('next_track')}
                  />
                </Flex.Item>
                <Flex.Item>
                  {is_admin_console ? (
                    <Button
                      icon={announce_track ? 'bullhorn' : 'eye-slash'}
                      color={announce_track ? 'green' : 'default'}
                      tooltip="Announce track title and artist in chat to all players when playing"
                      onClick={() => act('toggle_announce')}
                    >
                      {announce_track ? 'Announce: ON' : 'Announce: OFF'}
                    </Button>
                  ) : (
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
                  )}
                </Flex.Item>
                <Flex.Item>
                  <Button
                    icon={
                      playback_mode === 1
                        ? 'sync'
                        : playback_mode === 2
                          ? 'forward'
                          : 'arrow-right'
                    }
                    color={
                      playback_mode === 1
                        ? 'blue'
                        : playback_mode === 2
                          ? 'teal'
                          : 'default'
                    }
                    onClick={() =>
                      act('set_playback_mode', {
                        mode: (playback_mode + 1) % 3,
                      })
                    }
                  >
                    {playback_mode === 1
                      ? 'Loop Track'
                      : playback_mode === 2
                        ? 'Auto-Next'
                        : 'Play Once'}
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
              <input
                ref={fileInputRef}
                type="file"
                accept="audio/*,.wav,.mp3,.ogg,.flac,.m4a,.opus,.aac"
                disabled={uploading || serverUploading}
                onChange={handleFileSelected}
                style={{ display: 'none' }}
              />
              <Button
                fluid
                textAlign="center"
                icon="upload"
                color="blue"
                disabled={uploading || serverUploading}
                onClick={() => fileInputRef.current?.click()}
              >
                {uploading || serverUploading
                  ? 'Converting & Uploading...'
                  : 'Choose Audio File to Upload'}
              </Button>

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
                  <Table.Cell width={is_admin ? "115px" : "85px"}>Actions</Table.Cell>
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
                        {Boolean(is_admin) && (
                          <Button.Confirm
                            icon="trash"
                            color="red"
                            tooltip="Admin: Delete track"
                            onClick={() => act('delete_track', { track_id: track.id })}
                          />
                        )}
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
