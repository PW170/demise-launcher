# Demise Launcher

An independent launcher for the **Demise** Minecraft 1.8.9 client. No HMCL or other launcher needed.

## What it does

- Auto-downloads `demise-windows.jar` from Git LFS on first run
- Auto-downloads `demise.json` and `log4j2.xml` from the repository
- Downloads the Minecraft asset index from Mojang
- Detects JDK 17 on your system (or prompts for the path)
- Launches the Demise client directly

## Requirements

- **JDK 17** (Temurin/Adoptium recommended)

## Quick Start

1. Clone the repo (with Git LFS installed) **or** [download as ZIP](https://github.com/PW170/demise-launcher/archive/refs/heads/master.zip)
2. Double-click `launch.bat`
3. Enter your username
4. The first run downloads everything needed and starts the game

> **Note:** If you download as ZIP, the jar won't be included (Git LFS limitation). The launcher will download it automatically on first run (~363 MB).

## Structure

```
demise-launcher/
├── launch.bat              # The launcher script
├── versions/demise/
│   ├── demise-windows.jar  # Demise client (auto-downloaded via LFS)
│   ├── demise.json         # Version metadata
│   └── log4j2.xml          # Logging config
└── assets/                 # Minecraft assets
    └── indexes/
        └── 1.8.json        # Asset index (auto-downloaded from Mojang)
```
