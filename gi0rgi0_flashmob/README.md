# gi0rgi0_flashmob: Flash Mob, one command, and the street dances with you

**Works on Qbox, QBCore and ESX, and without a framework.** The script finds out by itself which one your server runs.

![A police officer dances in the middle of the road, and everybody behind the officer does the same step](../media/flashmob/cover.jpg)

You type `/flashmob`, choose a song, and your character puts a loudspeaker on the pavement and begins to dance. The people around you look up, come over and dance the same steps. Half a minute later there are forty.

- **The street joins in.** People of the game who walk, stand or sit nearby stop, come and line up behind you. Where too few are on the street, others come around the corner. At the end they clap and go on with their day.
- **Everybody is on the beat.** Each of the 21 moves is played exactly so fast that its steps fall on the beats of the song. Every player sees the same step at the same moment, also one who comes in the middle.
- **They know the song.** Where it gets quiet they dance calmly. Where the drums stop before a drop everybody stands still in the same pose, and with the drop all of them go off at once.
- **Other players join with E** and are in step at once. One step, and they are free again.
- **You lead.** With the arrow keys you choose the next move, and with the next bar everybody does it. If you do nothing, the dance follows the song.
- **Eight songs in five styles are in it already.** You may use them on your server, in streams and in videos: see [The songs that are in it](#the-songs-that-are-in-it).
- **No framework, no database, no library and no emote menu needed.** On Qbox, QBCore and ESX a job can decide who may start one.
- **Easy on your server.** While there is no flash mob, nothing runs.

| | |
|---|---|
| ![By day on Legion Square](../media/flashmob/street.jpg) | ![The menu with the songs](../media/flashmob/menu.jpg) |
| ![At night, in the light of the loudspeaker](../media/flashmob/night.jpg) | ![From above](../media/flashmob/above.jpg) |

The pictures show eighty people (`Config.Dancers = 80`). As it comes, the script takes forty.

It speaks the language of your txAdmin: English, French, German, Spanish, Portuguese, Italian, Dutch, Polish and Turkish.

Version 1.0.1. Tested in the game on Qbox, QBCore and ESX with version 1.0.0 (GTA V Legacy, FXServer 38435). On all three: the menu, a flash mob from the first beat to the applause, people of the street who come, the loudspeaker, another move, out with one step and in again with E, a start by another script, and that nothing is left over. On Qbox also: every move, the crowd on Legion Square and in the middle of Vinewood Boulevard with its cars, a hundred dancers, a shot beside them, and a restart of the script in the middle. More than 600 automatic tests check the rest: the rules of the server on Qbox, QBCore and ESX, several players with a game of their own each who have to be in step, players who do anything at any moment, and the menu in nine languages at six screen sizes. If you find an issue with loads of players at the same time, tell us and we'll adjust it.

## Install
1. Download `gi0rgi0_flashmob-1.0.1.zip` from the [Releases](https://github.com/Gi0rGi087/gi0rgi0-fivem/releases) page and put the `gi0rgi0_flashmob` folder in your server's `resources` folder. Keep the name of the folder.
2. Add `ensure gi0rgi0_flashmob` to `server.cfg`, after your framework if you have one.
3. Restart the server. It needs OneSync. With txAdmin that is on, unless you have switched it off.

The folder has 12 MB, nearly all of it songs. Every player downloads it when they join for the first time, and once more after every change in it, also if that was only a line in `config.lua`: FiveM packs all of it together.

Then type `/flashmob` in the game, best in a place with some room and people.

## What to press

| Where | Keys |
|---|---|
| anywhere outside | `/flashmob` opens the menu: up and down to choose, Tab for the next style, left and right for your volume, Enter starts it. `/flashmob house` begins at once, with the name of a style that has a song, or with the name of a song. If a style has more than one song, they take turns |
| while you lead | arrow keys left and right: the next move for everybody. Backspace, or `/flashmob` again: the end |
| near somebody else's flash mob | E: dance along |
| while you dance | walk, jump, duck: you are out. The others go on, until the one who started it is 45 metres away |
| anywhere | `/flashmob volume 40`: how loud you hear them. 0 = no music. It stays, also after a restart of the game |

If you are dead, handcuffed, in a vehicle or in the water, you cannot dance, and if it happens while you dance, you stop. If somebody fires a shot beside them, it is over and everybody runs. If you close the menu before it begins, nothing happens.

## Who may start one, where and how often
Without a change everybody can. All of this is in `config.lua`:

| You want | Do this |
|---|---|
| only some jobs | `Config.Everyone = false` and `Config.Jobs = { dj = 0, police = 3 }`. The number is the lowest grade |
| only some people, or you have no framework | `Config.Everyone = false`, and in `server.cfg`: `add_ace group.party flashmob.use allow` |
| nowhere near some places | `Config.NotHere`. The hospitals and police stations of the map stand there already. If your server has others, write them into it |
| only at some places | `Config.OnlyHere` |
| less often | `Config.Pause` (5 minutes for the player), `Config.Rest` (1 minute for the place) |
| fewer at the same time | `Config.Total` (3), and `Config.Apart` (160 metres between two) |
| shorter or longer | `Config.Minutes` (3). It ends where the song comes to an end |
| staff who are not admins with all commands | `add_ace group.mod flashmob.staff allow` in `server.cfg`. On QBCore the rank "admin" needs a line of its own: `add_ace qbcore.admin flashmob.staff allow` |

If the group is new, it needs its people too, one line for each in `server.cfg`: `add_principal identifier.fivem:1234567 group.party`.

Staff start one anywhere and without a pause. `/flashmob stop` ends the one beside them, `/flashmob clear` all of them. In the server console: `flashmob clear`, and `flashmob` alone lists them.

Everybody may join, whoever has started it.

## The songs that are in it
<!-- rule: written by tools/flashmob/credits.py from music.lua -->
You may use them on your server, in streams and in videos, and nobody has to be named. One of them is ours, and the artists of the other seven have given them to everybody (CC0). We cannot promise that no platform ever reports one of them by mistake. If it happens, `MUSIC-SOURCES.md` says where each of them comes from.
<!-- end of the rule -->

<!-- songs: written by tools/flashmob/credits.py from music.lua -->
| Song | Artist | Licence | From | Changed |
|---|---|---|---|---|
| Four Way Stop | Gi0rGi0 | see LICENSE | made for this script |  |
| Vengeance Electro | Of Far Different Nature | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://opengameart.org/content/vengeance-electro> | shortened, louder, more bass |
| Still | sdacfn | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://opengameart.org/content/still> | shortened, louder, more bass |
| Tropical House | Flavio Concini | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://archive.org/details/tropical-house> | shortened, louder, more bass |
| Tropical Welcome | Ondrosik | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://freemusicarchive.org/music/ondrosik/no-words/tropical-welcome-intro/> | shortened, louder, more bass, its whole name is "Tropical Welcome intro" |
| Livurtiral | Árcaliego and Luidánt | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://archive.org/details/xuafliutxo> | shortened, louder, more bass |
| Consternation At The Disco | Wax Lyricist | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://freemusicarchive.org/music/wax-lyricist/the-wax-lyricist/consternation-at-the-disco/> | shortened, louder, more bass |
| Bouncy Beats | John Bartmann | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | <https://freemusicarchive.org/music/John_Bartmann/Public_Domain_Soundtrack_Music_Album_One/bouncy-gypsy-beats/> | shortened, louder, more bass, its whole name is "Bouncy Gypsy Beats" |
<!-- end of the songs -->

"Livurtiral" is sung in Spanish and is about a night out with alcohol. If your server does not want that, delete `music/rnb/livurtiral.ogg` and its line in `music.lua`: then its style is not in the menu either. If you put a video on YouTube, better take another song than "Bouncy Beats", because it could be reported there by mistake.

You can take each of them out: delete its file and its line in `music.lua`. A style without a song is not offered any more. For those that you keep, please leave the artist, the licence and the link there.

## Settings
All in `config.lua`, each with a line that explains it: besides those above the command, a key, the language, how many dance at most (`Config.Dancers`, 0 to 120), whether others come around the corner (`Config.Extras`), how far and how loud the music is (`Config.Reach`, `Config.Volume`), the loudspeaker and its light. If a setting cannot be used, the server console says so in one line when the script starts, with its name and what counts until then.

**Other words or another language:** `texts.lua`. Copy a block, change the two letters to those of txAdmin and translate it. Leave `%s`, `%d` and `%%` as they are. You are welcome to send it to us.

## For your other scripts
On the server:

```lua
local id, why = exports.gi0rgi0_flashmob:Start(vector4(195.2, -933.8, 29.7, 144.0), 'house', { dancers = 60, minutes = 5 })
local mob = exports.gi0rgi0_flashmob:Get(id)           -- { id =, style =, name =, dancers =, players =, seconds =, over =, x =, y =, z =, ... }, or nothing
exports.gi0rgi0_flashmob:Stop(id)
```

- **Start** wants the place where the first of them stands, on the ground, and the direction in which they look. Then the song: its style, its name or its file. In the last brackets: `dancers`, `minutes`, `street = false` (nobody of the street is asked), `extras = false` (nobody comes around the corner), `world` (the routing bucket). The last two arguments can be left out. It returns a number, or `false` and the reason: `'no_song'`, `'too_close'` to another one, or `'failed'`.
- **List** returns all of them.
- Rights, places and pauses do not count here. The people come as soon as a player is within 60 metres. When your script stops, its flash mobs end.

An event tells you about every change:

```lua
AddEventHandler('gi0rgi0_flashmob:changed', function(id, what, player)
    print(id, what, player)     -- what: 'start', 'join', 'leave', 'stop', 'over', 'left', 'shot' or 'gone'. player: 0 = a script or the server
end)
```

`'over'`: its time is up. `'left'`: whoever led it has gone away. `'gone'`: the applause is over and nothing of it is there any more. Use `AddEventHandler` as shown and not `RegisterNetEvent`, or players could send it too.

In the game of a player: `exports.gi0rgi0_flashmob:Dancing()` returns the number of the flash mob in which they dance right now, or `false`. `exports.gi0rgi0_flashmob:IsDancer(ped)` says whether this person of the game is one of the dancers.

**Your own framework?** `bridge.lua` asks for the job of a player and whether they are dead or handcuffed. It is short, and you can change it.

## Updating
Put the files of the new version over the old ones, but keep those that you have changed: `config.lua`, `music.lua`, `texts.lua`. If you have taken a song out, delete its file once more. Then type `ensure gi0rgi0_flashmob`, and the server console says if something in your files does not fit any more.

## Good to know
- The people who dance are built by each player's game itself, so they cost the network nothing, and they cannot be hurt. A script that takes whoever is nearest on the street, for example to sell them something, can take a dancer too: they dance on all the same. If you do not want that, ask `IsDancer` (above) in that script.
- When somebody of the street has reached their place, the script takes the real one away and shows its own in the same clothes, because the game would let them walk on after a few seconds.
- If a script of yours switches off the people of the street, all of them come around the corner.
- A game can have 256 people at the same time, players and drivers included. From 200 on this script makes no more of them. So with two flash mobs of 120 in sight of each other some are missing, until the first one is over.
- On a road the cars of the game wait in front of them. Whoever drives into them stops as at a wall: nobody is hurt, and the dance goes on.
- After a restart of the server or of the script all flash mobs are gone.
- A weapon goes away when somebody begins to dance, also one of ox_inventory. He takes it out again himself.
- Players in another routing bucket see and hear nothing of it.

## Support
Ask on [Discord](https://discord.gg/ZjPdwwHEvv), open an [issue](https://github.com/Gi0rGi087/gi0rgi0-fivem/issues) and start the title with `[Flash Mob]`, or email gi0rgi087gaming@gmail.com.

Dance battles, crowds in costume, your own songs and a Latin style: [Flash Mob Pro](https://gi0rgi0.tebex.store/package/7912597).

## More from Gi0rGi0
| Pro edition | What it does | Store, tax included |
|---|---|---|
| [Car Meet Pro](https://gi0rgi0gaming.com/gh/car-meet-pro) | A car show that runs by itself: players sign up with one key, everybody votes, and the winner drives onto the stage. | [USD 9.99](https://gi0rgi0.tebex.store/package/7919182) |
| [Flash Mob Pro](https://gi0rgi0gaming.com/gh/flash-mob-pro) | Two crews dance against each other, and the crowd walks over to the better one. With crowds in costume and your own songs. | [USD 9.99](https://gi0rgi0.tebex.store/package/7912597) |
| [Press Conference Pro](https://gi0rgi0gaming.com/gh/press-conference-pro) | One command puts up a stage with your logo, and it is live on every television of the city. Nine stages, and your own. | [USD 9.99](https://gi0rgi0.tebex.store/package/7912294) |
| [Street Banners Pro](https://gi0rgi0gaming.com/gh/street-banners-pro) | Up to 200 streets, banners across the road, a timetable for days and hours, and a panel in the game. | [USD 9.99](https://gi0rgi0.tebex.store/package/7906830) |
| [Item Kits Pro](https://gi0rgi0gaming.com/gh/item-kits-pro) | A claim menu with pictures: daily and weekly kits, for jobs and VIPs, with items and money. | [USD 7.99](https://gi0rgi0.tebex.store/package/7898993) |
| [Pro Bundle](https://gi0rgi0gaming.com/gh/pro-bundle) | All five Pro editions in one purchase. | [USD 29.99](https://gi0rgi0.tebex.store/package/7926811) |

[All 13 free scripts](https://github.com/Gi0rGi087/gi0rgi0-fivem), each with its source code.

## Licence
The code is MIT. Our song, the applause and the loudspeaker are free on every server and in streams and videos, but not for resale: `LICENSE`. The songs by other artists have their own licences: `MUSIC-SOURCES.md`. The letters are Barlow Condensed, under the SIL Open Font License, see `html/FONT-LICENSE.txt`.

This product is not approved, sponsored, or endorsed by Rockstar Games.
