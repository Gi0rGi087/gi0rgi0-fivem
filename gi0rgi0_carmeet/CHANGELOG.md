# Changelog

## 1.0.4

- **Nobody gets stuck in the meet any more.** When it came up around a player who stood there, he could be caught in the DJ desk and not even jump out of it. Now an object that comes up around you is not solid for you until you have left it.

To update: replace the folder, then put your own `config.lua`, `layout.lua` and the PNGs in `pictures` back, and restart the server. The objects are the same, so your players download nothing again.

## 1.0.3

- **Your own logo:** a picture whose name was only nearly right (`gi0_flag.PNG`, `flag.png`, `gi0_flag.png.png`) was ignored without a word. Now the server console says how to call it. For this your server has to be FXServer 12078 or newer.
- **An object that another script has deleted comes back** by itself. Before, it was gone until the player had been far away.
- `Config.Place` may be written in any way: `vector3`, `{ x = ..., y = ..., z = ... }` or only the numbers. Before, no meet stood and nobody told you why. If it is no place at all, the console says so.
- `Config.Command = '/carmeet'`, with the slash, works, and so does `Config.ScreenPage` without `https://`.
- The console names a command of two words, a distance that is no number, and a turn in `layout.lua` that is a word. With such a turn no player saw a single object.
- `/carmeet` typed twice in a row could bring the game's own parked cars back into the meet.

To update: replace the folder, then put your own `config.lua`, `layout.lua` and the PNGs in `pictures` back, and restart the server. The objects are the same, so your players download nothing again.

## 1.0.2

- Your own logo stays. When the script had been started again, or when our objects stand on your own map, a player who went far away and came back could see our pictures instead of yours.

## 1.0.1

- When the script was started again while players were online, they saw our pictures instead of your own logo until they left the server. The same happened to a web page on the LED wall. Both come back by themselves now.

## 1.0.0

First release: a complete car meet with one command, 34 objects (53 with all colours), light at night, your own logo, a web page on the LED wall.
