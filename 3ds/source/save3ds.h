// Mousetide 3DS save file: settings, best runs and the current run, written atomically to the SD card.
// Plain stdio, so it also runs on the Mac for tests.
#ifndef GAME_SAVE3DS_H
#define GAME_SAVE3DS_H

#include <stdbool.h>
#include <stddef.h>
#include "name.h"
#include "session.h"

#define SAVE3DS_MAGIC 0x44334648u   // "HF3D"
#define SAVE3DS_VERSION 2   // 2: 240 mice in Game. Version 1 (milestone 1, 96 mice) still loads.
#define SAVE3DS_PATH GAME_DIR "/save.dat"
#define SAVE3DS_OLD_PATH OLD_GAME_DIR "/save.dat"
enum { SAVE_OK, SAVE_MISSING, SAVE_DAMAGED };

// Size of a save file: header 8, settings 5, seen and runs 12, Game, checksum 4.
#define SAVE3DS_FILE_BYTES (8 + 5 + 12 + sizeof(Game) + 4)

// Writes the file's bytes (SAVE3DS_FILE_BYTES) into out, a snapshot of s, and returns that count. No I/O.
size_t save3ds_encode(const Session *s, unsigned char *out);
// Creates the parent folders, writes path.tmp (n bytes), then renames it over path. Safe on any thread.
bool save3ds_write_bytes(const char *path, const unsigned char *bytes, size_t n);
// Creates the parent folders, writes path.tmp, then renames it over path.
bool save3ds_write(const char *path, const Session *s);
// Fills settings, runs, hasGame and g. Anything but SAVE_OK leaves the session at session_init defaults.
// If path is missing but a complete path.tmp exists (power cut during a save), that is used.
int save3ds_read(const char *path, Session *s);
// save3ds_read, but if there is no save at path yet, the one at oldPath (from before the game was renamed) is used.
// The old file is left as it is; the next save goes to path.
int save3ds_read_or_old(const char *path, const char *oldPath, Session *s);

#ifdef SAVE3DS_TEST_HOOKS
// Host tests only (make test3ds): the rename save3ds_write uses, so a test can act like the 3DS's, which won't
// replace an existing file. Defaults to rename. Not in the 3DS build.
extern int (*save3ds_rename)(const char *from, const char *to);
#endif

#endif
