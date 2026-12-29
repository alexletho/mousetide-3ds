// The game's name on the 3DS and its folder on the SD card. APP_TITLE and TARGET in 3ds/Makefile, Title in
// 3ds/cia/app.rsf and SD_FOLDER in 3ds/tools/emu.env must match.
#ifndef GAME_NAME3DS_H
#define GAME_NAME3DS_H

#define GAME_NAME "Mousetide"
#define GAME_DIR "sdmc:/3ds/" GAME_NAME
// The folder of versions before the game was renamed: their save is still loaded, never written.
#define OLD_GAME_DIR "sdmc:/3ds/Holdfast"

#endif
