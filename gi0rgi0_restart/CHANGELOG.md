# Changelog

## 1.0.2

- **The server console now names every line in `config.lua` that cannot be used,** and says what counts until then. `Config.Volume = 25` was as loud as it can be, `0,5` with a comma was silent, and a card at 60 or 20 minutes never came: nobody told you.
- `Config.Clock = false`, `Config.Volume = false` and `Config.Fade = 'false'` did nothing. Now they switch the clock, the tones and the black screen off.
- `Config.Command = '/restartclock'`, with the slash, works. `restart` and `stop` are names that FiveM uses itself: the console says so and the usual name counts.
- `Config.Language = 'pt-BR'` gave English. Now it is Portuguese.
- If FiveM lost the question of a player's game while he joined, he saw no clock until the next warning of txAdmin, and after `/restartclock` none at all. Now his game asks again until the server answers.
- Long texts of your own in `texts.lua` go on in a second line, before they ran out of the screen.

To update: replace the folder, then put your own `config.lua` and `texts.lua` back.

## 1.0.1

- A language written in capitals in `config.lua`, for example `Config.Language = 'FR'`, gave English. Now it does not matter how you write it.

## 1.0.0

First release: a sign 30 and 15 minutes before a restart, a small clock for the last five minutes, a large one in the last minute, a black screen at the end, "Restart cancelled", nine languages, exports for other scripts.
