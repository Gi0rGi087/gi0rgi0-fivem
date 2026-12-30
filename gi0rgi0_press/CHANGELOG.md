# Changelog

## 1.0.2

- **Through a wall:** whoever pressed E at a lectern, a chair or a camera that stood on the other side of a wall was put there after a few seconds all the same. Now he stays where he is and reads "Something is in the way".
- **A weapon of ox_inventory came back into his hand** at the lectern, on a chair and at a camera. Now it stays away until he takes it out again.
- **A name with a sign that turns a row round** stood backwards in the picture of the television camera. Now such signs are left out of names.
- **Staff who got their rights while they played** read nothing at a lectern where somebody else spoke, until they joined again. Now it asks again every few seconds while they stand there.

To update: replace the folder and put your own `config.lua` and your files in `pictures` back, and `texts.lua`, `layout.lua` and `bridge.lua` if you have changed them. The objects are the same, so your players download nothing again.

## 1.0.1

- **An object could be missing for half a minute,** for example the wall, and the F8 console asked whether the folder "stream" is complete, although it was. That happened to whoever walked away, or pressed Backspace, before the game had loaded the object, and came back more than a minute later. Now it stands there as soon as the game has it.
- **A look with a logo that is not in the folder `pictures`:** in the picture of the television camera an empty box stood beside the name. Now the name stands there without it. The server console names the missing file, as before.
- **On ESX an admin could not send a speaker away.** At a lectern where somebody else spoke he read nothing, and E did nothing. ESX gives him his rights only with his character, and the script had asked for them before that. Now it looks again when his character is loaded, and after `/setgroup`.
- **The lines above the map stood in the picture of the television camera,** exactly where the name of the speaker is. As long as somebody looks through the camera they are hidden now, those of other scripts too.

To update: replace the folder and put your own `config.lua` and your files in `pictures` back, and `texts.lua`, `layout.lua` and `bridge.lua` if you have changed them. The objects are the same, so your players download nothing again.

## 1.0.0

First release: a small and a large press conference with one command, your own logo on wall, lectern and flag, a voice that carries further from the lectern (pma-voice or the voice of the game), chairs to sit on, television cameras to look through with a name at the bottom, rights by job or permission, nine languages, exports for other scripts.
