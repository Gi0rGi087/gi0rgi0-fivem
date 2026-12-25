# Changelog

## 1.0.1

- **No signs after joining:** while somebody joins a server with many scripts, FiveM can lose the question with which his game asks for the signs. Then he saw none, and a pump with our line charged him the petrol script's own price, until he joined again. Now his game asks again every ten seconds until the server has answered.
- **qb-fuel, and your own scripts that ask `Price(player)` on the server:** if the message about his vehicle got lost in the same way, a truck paid the price of regular and not that of diesel. Now his game says it until the server has heard it.
- Qbox, QBCore or ESX started again while the server runs: the first question of a player with a job was refused. Now it works at once.

To update: replace the folder, then put your own `config.lua` and your picture in `pictures` back, and `stations.lua` and `texts.lua` if you have changed them, and restart the server. The line in your petrol script stays as it is. The signs that your staff have put up and all prices stay, the server keeps them outside of this folder. The objects are the same, so your players download nothing again.

## 1.0.0

First release: a tall and a small sign with up to four lines, a sign at each of the 27 petrol stations of the map, prices from nine petrol scripts, pumps that charge what the sign says, changing prices at the sign, prices that move by themselves, your own name or picture at the top, nine languages, exports for other scripts.
