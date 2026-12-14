# Hades macOS – Xbox Controller Stick Fix

An unofficial workaround for incorrectly mapped or inverted Xbox controller stick axes in **Hades on macOS**.

The workaround replaces the SDL2 dynamic library bundled with Hades with SDL **2.32.10**, built locally from the official SDL source repository. The replacement is built for both Apple Silicon (`arm64`) and Intel (`x86_64`) Macs.

> **Tested configuration:** Hades installed at `/Applications/Hades.app` on an Apple Silicon Mac. The user who tested this workaround confirmed that the controller sticks worked correctly after the replacement. Other Hades versions, macOS versions, and controller models have not yet been verified.

## What the scripts do

- `scripts/build.sh` downloads the official SDL `release-2.32.10` source and builds a universal macOS SDL2 dynamic library.
- `scripts/install.sh` backs up Hades' original SDL2 binary, installs the locally built library, and sets the install name expected by Hades.
- `scripts/uninstall.sh` restores the backup.

The scripts do **not** distribute Hades files or a prebuilt SDL binary. SDL is downloaded and compiled on the user's Mac.

## Requirements

- macOS
- Xcode Command Line Tools (`xcode-select --install`)
- CMake
- Git
- Permission to modify the Hades application in `/Applications`

Install CMake with Homebrew if needed:

```bash
brew install cmake
```

## Build

From the repository directory:

```bash
chmod +x scripts/*.sh
./scripts/build.sh
```

The build output is placed at:

```text
build/libSDL2-2.0.0.dylib
```

## Install

Quit Hades completely, then run:

```bash
./scripts/install.sh
```

The installer uses `/Applications/Hades.app` by default. To specify another location:

```bash
HADES_APP="/path/to/Hades.app" ./scripts/install.sh
```

The original SDL2 binary is backed up as `SDL2.backup-original` beside the original binary. The installer will not overwrite an existing backup.

## Uninstall

Quit Hades, then run:

```bash
./scripts/uninstall.sh
```

Or specify a different app location:

```bash
HADES_APP="/path/to/Hades.app" ./scripts/uninstall.sh
```

## Important notes

- This replaces a library inside the Hades application bundle. Game updates may overwrite the change; rerun the installer after verifying that the updated game still has the same SDL2 layout.
- Keep the backup until you have tested the game successfully.
- If Hades refuses to launch after installation, restore the original library with `scripts/uninstall.sh`.
- This is an unofficial community workaround, not an officially supported patch.
- Not affiliated with Supergiant Games or the SDL project.

## License

The scripts in this repository may be used and modified under the MIT License. SDL itself is a separate project and remains under its own license. See the [SDL repository](https://github.com/libsdl-org/SDL) for its licensing information.
