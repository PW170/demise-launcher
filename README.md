# Demise Launcher

An independent launcher for the **Demise** Minecraft 1.8.9 client.

## What it does

- Auto-downloads `demise-windows.jar` from GitHub Releases on first run
- Auto-downloads `demise.json` and `log4j2.xml` from the repository
- Downloads the Minecraft asset index from Mojang
- Detects JDK 17 on your system (or prompts for the path)
- Launches the Demise client directly - no HMCL or other launcher needed

## Requirements

- **JDK 17** (Temurin/Adoptium recommended)

## Quick Start

1. Clone or download the repository
2. Double-click `launch.bat`
3. Enter your username
4. The first run will download the client jar (~363 MB) and set up everything

## Setting up a GitHub Release

The launcher needs `demise-windows.jar` available as a Release asset:

1. Go to https://github.com/PW170/demise-launcher/releases
2. Click **Create a new release**
3. Tag: `v1.0.0`
4. Upload `versions/demise/demise-windows.jar` as a release asset
5. Publish the release

After that, the launcher will auto-download the jar on first run.

## How it works

```
demise-launcher/
├── launch.bat              # The launcher script
├── versions/demise/
│   ├── demise-windows.jar  # Demise client (auto-downloaded)
│   ├── demise.json         # Version metadata (auto-downloaded)
│   └── log4j2.xml          # Logging config (auto-downloaded)
└── assets/                 # Minecraft assets (auto-downloaded index)
```

The launcher launches the game directly via `net.minecraft.client.main.Main`, bypassing any third-party launcher.
