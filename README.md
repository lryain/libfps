# Liblast
A libre multiplayer FPS game and framework built using Godot game engine and a fully open-source tool chain.

## How to edit the game
### 1. Clone the git repository
Downloading an archive of the source code will not work, because we're using Git LFS to store binary files

```
git clone git@codeberg.org:Liblast/Liblast.git
git cd Liblast
git lfs install
git lfs pull
```

### 2. Open the project in Godot
Liblast's main branch sticks to the latest stable version of Godot 4.
Once you have Godot editor, run it and import the game project.
The game project is located in `Liblast/src/game/project.godot`

### 3. Install required Add-ons
After the project imports and opens in the editor, head over to Godot's Asset Library and install the following add-ons:
- Godot Jolt by mihe
- Panku Console by k2kra

### 4. Install recommended Add-ons
The following add-ons aren't necessary, but might make your life easier:
- Little Camera Preview by anthonyec - helps a lot with adjusting camera positions
- TODO Manager (Godot 4) by OrigamiPete - helps keeping track of actionable comments in the source code
- Project Time Tracker by victormajida - helps track how much time are you spending on the project

### 5. Reload the project
Godot will ask you to restart the editor after you install each add-on, but you can safely do that once after all add-ons are set up.


### 6. Run the game
After you reload the project, make sure everything works by hitting `F5` to start the game.
If the game starts and you can join the public server or start a local one - you're all set!
