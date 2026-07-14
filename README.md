# Demise Launcher

A lightweight Windows batch launcher for the **Demise** Minecraft client.

## Requirements

- **Demise client** installed (version `demise-windows.jar` in `versions/demise/`)
- **JDK 17** (Temurin/Adoptium recommended)

## Usage

1. Download `launch.bat`
2. Place it in your game directory (where `versions/demise/demise-windows.jar` is located)
3. Double-click `launch.bat`
4. Enter your username when prompted
5. The launcher will find JDK 17 and start the game

> On first run, you will be prompted for the game directory path if it cannot be detected automatically.

## How it works

The launcher:
1. Detects its own location and looks for `versions/demise/demise-windows.jar`
2. Searches for JDK 17 in common install locations (`Program Files`, `JAVA_HOME`, etc.)
3. Prompts for a username
4. Launches the Demise client directly via `net.minecraft.client.main.Main`

## Notes

- Minecraft assets must be present in `assets/` (index `1.8`)
- Native libraries are loaded from `versions/demise/natives-windows-x86_64/`
- The launcher saves your game directory to `.launcher_config` for convenience
