# Changelog

## 1.0.1

- **`Config.AllowEveryone = 'false'`, with quotation marks, opened the command to every player.** Now it is understood. If the line says neither true nor false, the command stays closed.
- **One vehicle could stop all others.** A display vehicle with a mistake in its line, or a vehicle that was deleted at the wrong moment, ended the timer: no vehicle changed its livery any more until you started the script again. Now each vehicle is looked after for itself.
- `Config.Command = false` stopped the script with an error, so the display vehicles never came. Now it means: no command. The name may also be written with the slash.
- When a player came while the vehicle was changing and then drove it away, it kept some livery from the middle. Now it gets back the one it had before, whoever drives it.
- A display vehicle that was deleted and could not be made again at once was gone until the next start. Now the script tries again every minute.
- The server console names every line in `config.lua` that cannot be used, and says what counts until then. The coordinates of a display vehicle may be written as `vector4`, `vector3` with a `heading` beside it, or `{ x = ..., y = ..., z = ... }`.

To update: replace the folder, then put your own `config.lua` back.

## 1.0.0

First release: `/liverycycle` for the vehicle you sit in, display vehicles that are there when the server starts, both kinds of liveries, and the old livery back at the end.
