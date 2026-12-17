# Little Paws: The Way Home

A four-level 2D platform adventure made in Godot 4.

## Open and play
1. Open `project.godot` in Godot 4.3 or newer.
2. Press **F6/F5** or click **Run Project**, then click **START ADVENTURE**.

## Controls
- Move: **A/D** or **Left/Right arrows**
- Jump: **Space**, **W**, or **Up arrow**
- Jump onto the visible terrain platforms in Level 2.
- Run: hold **Shift** while moving to run faster and escape the dog.
- Talk / use: **E**
- Sound: adventure music plays from the title screen through the game; the kitten meows when jumping, fish sound when collected, hurt sound on damage, the dog barks when it spots or jumps at the kitten, and the rabbit squeaks when it arrives.
- Character sprites: the kitten and rabbit animate while moving; the dog uses its idle, walk, run, jump, and attack sheets.

## The journey
1. **Forgotten Forest** — collect four visible healing fish. Bunny runs alongside the kitten and helps guide it to the gate.
2. **Whispering Cave** — the kitten jumps onto the first platform as the level begins. Then cross five raised platforms with aligned landings and clear gaps. Collect four fish along the platforms, jump over bubbling purple slime, and run from the dog after it wakes farther along. The dog jumps too. Two checkpoints save progress through the cave. The camera follows the kitten, and the gate is at the far end. If the dog catches the kitten, the game ends and returns you to the start screen.
3. **Abandoned Ruins** — avoid the dog while collecting four fish, then press **E** at the numbered runes in the displayed order: **2, 3, 1**. If the dog catches the kitten, the game ends and returns you to the start screen.
4. **The Way Home** — collect four fish, outrun the sleeping dog when it wakes and spots you, and reach the home gate.

The kitty, dog, rabbit, world-tile decorations, backgrounds, and Press Start 2P pixel font use the supplied assets.




## Enhanced build notes
- Added large touch controls for LEFT, RIGHT, JUMP, RUN, and TALK for phone/tablet play.
- Kept keyboard controls: A/D or arrow keys to move, SPACE/W/UP to jump, SHIFT to run, and E to interact.
- Set the project display stretch aspect to Keep so the 16:9 game view scales without stretching the artwork.
- Main gameplay, sprites, levels, audio, collectibles, dog chase, cave hazards, and rune puzzle are retained.

Open `project.godot` in Godot 4.x and press F6/F5 to run. For Android, configure an Android export preset and export an APK/AAB from Project > Export.
