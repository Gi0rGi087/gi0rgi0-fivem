# Changelog

## 1.0.2

- **"Fancy" letters in the name of a street or a season** got a word past `Config.BadWords`: bold, circled or very wide letters, letters with strokes, or a sign that turns the row round. Now they are read like plain letters.

To update: replace the folder and put your own `config.lua` and your pictures back, and `texts.lua` and `bridge.lua` if you have changed them. Your streets stay, and the objects are the same, so your players download nothing again.

## 1.0.1

- **A player could see no banners until he joined again.** While he joins a server with many scripts, FiveM throws away what his game says when it is very much at once. Our script asked for the banners only once. Now it asks every ten seconds until it has them.
- **`Config.Command = 'bannersstaff'`** made every player staff. This name is not taken any more.
- **The server console names what it had swallowed:** a command of two words (`'street banners'`, nobody could type it), jobs in one text (`'police, mayor'`), a number with a comma (`5,5` counted as 5), and whatever is no name of a file in `Config.Pictures`. Each line says how to write it.
- `Config.BadWords` as one text (`'fuck, shit'`) or as names (`fuck = true`) forbade nothing. Now it is read as a list.
- QBCore or ESX started again while the server runs: the first `/banners` of somebody with one of your jobs was refused, and handcuffs did not count once. Now both are right at once.
- If the server hung for more than five seconds when you pressed Enter, the list said "That did not work", and Enter did not help any more, although the banners hung. Now the list closes as soon as the answer is there.
- `texts.lua` with the English block turned into another language stopped the script with an error. Now the console says what is missing.

To update: replace the folder and put your own `config.lua` and your pictures back, and `texts.lua` if you have changed it. `bridge.lua` has changed: if you have written something of your own into it, copy that into the new one. Your streets stay, and the objects are the same, so your players download nothing again.

## 1.0.0

First release.
