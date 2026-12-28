# Changelog

## 1.0.3

- **Sounds:** on servers with many sound files ours stayed silent. They come out of the script's own page now. In the game on Qbox all eight play in full length: from 10 metres the bang has two thirds of its loudness, from 24 metres one third, and in front of a shop it is as loud as inside.
- **A weapon of ox_inventory came back into his hand** while he pulled the shutter down or pushed it up. Now it stays away until he takes it out again.

To update: replace the folder, then put your own `config.lua` and your files in `pictures` back, and `texts.lua` if you have changed it, and restart the server. Your shutters stay, the server keeps their list outside of this folder. The objects are the same.

## 1.0.2

- **No shutters after joining:** while somebody joins a server with many scripts, FiveM can lose the question with which his game asks for the shutters. Then he saw none until he joined again, and walked through those that were shut. Now his game asks again every ten seconds until the server has answered. The same at a shutter: if the question what he may do there gets lost, his game asks again after one second. Before, it took ten.
- **Two of your staff at the same shutter:** when one of them changed it while the other had its panel open, that panel closed and said "This shutter is gone." Now it stays open, shows what is chosen now, and says why.
- **`Config.Command` with two words:** a command is one word, so `'roller shutter'` became `/rollershutter`, and nobody told you. Now the server console says so.

To update: replace the folder, then put your own `config.lua` and your files in `pictures` back, and `texts.lua` if you have changed it, and restart the server. Your shutters stay, the server keeps their list outside of this folder. The objects are the same, so your players download nothing again.

## 1.0.1

- From inside a shop the see-through shutter now fits itself as from the street: the same width, at the same place. Inside a hall that is as wide as its door, for example Los Santos Customs in Burton, it did not find the door before, and the picture looked into the hall.
- The two sides of a door are looked for from the ground of the door and no longer from your feet, and low enough to meet a kerb. So a door is as wide from close by as from the other side of the street.
- Where nothing can be measured and you move it to the door with the keys, the script asks once more on which side the shop is.

## 1.0.0

First release: a steel roller shutter that players pull down and push up by hand, with the sound of its slats, a see-through one that fits itself to the opening, colour, picture and name on the steel, rights for each shutter, opening hours by the game or the real clock, nine languages, exports for other scripts.
