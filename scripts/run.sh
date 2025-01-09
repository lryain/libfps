#!/bin/bash
PWD=$( pwd | sed 's/\/$//')
if [[ "$PWD" != *"Liblast/scripts" ]]; then
    echo "Script is running from the incorrect place($PWD)."
    echo "Run this script from the Liblast/scripts folder."
    exit 1
fi
#check for dependencies
required_commands=("git" "git-lfs" "unzip" "wget")
missing_commands=()
for cmd in "${required_commands[@]}"; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "Command '$cmd' is missing."
        missing_commands+=("$cmd")
    fi
done
if [ ${#missing_commands[@]} -gt 0 ]; then
    exit 1
fi
# install git-lfs
cd ..
git lfs install
git lfs pull
cd ./src/game/
# set Godot version
GODOT_VER="4.2.2-stable"
#GODOT_VER="4.3-beta3"
# download Godot
wget "https://github.com/godotengine/godot-builds/releases/download/$GODOT_VER/Godot_v""$GODOT_VER""_linux.x86_64.zip"
unzip "Godot_v""$GODOT_VER""_linux.x86_64.zip"
rm "Godot_v""$GODOT_VER""_linux.x86_64.zip"
mv "Godot_v""$GODOT_VER""_linux.x86_64" "./godot"
# install required add-ons
cd addons
wget "https://github.com/godot-jolt/godot-jolt/releases/download/v0.12.0-stable/godot-jolt_v0.12.0-stable.zip"
unzip "godot-jolt_v0.12.0-stable.zip"
rm "godot-jolt_v0.12.0-stable.zip"
git clone "https://github.com/Ark2000/PankuConsole.git"
mv -v PankuConsole/addons/panku_console/ .
rm -rf PankuConsole/
cd ..
# import assets
./godot --headless --import
# run game
./godot