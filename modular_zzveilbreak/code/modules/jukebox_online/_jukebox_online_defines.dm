// Defines directory paths, network timeouts, channel bounds, and listener mute bitflags for the online jukebox system.
#define JUKEBOX_MUSIC_DIR_NAME "jukebox_music"
#define JUKEBOX_SOUNDS_DIR_NAME "jukebox_music/sounds"
#define JUKEBOX_LIBRARY_FILE_NAME "jukebox_music/music_library.json"

#define JUKEBOX_HTTP_TIMEOUT (30 SECONDS)
#define JUKEBOX_DOWNLOAD_COOLDOWN (10 SECONDS)
#define JUKEBOX_MAX_LIBRARY_TRACKS 50

#define JUKEBOX_CHANNEL_MIN 190
#define JUKEBOX_CHANNEL_MAX 1000

#define ONLINE_JUKE_MUTE_DEAF (1<<0)
#define ONLINE_JUKE_MUTE_PREF (1<<1)
#define ONLINE_JUKE_MUTE_RANGE (1<<2)
