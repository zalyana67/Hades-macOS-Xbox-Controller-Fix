# Hades-macOS-Xbox-Controller-Fix
# Hades macOS – Xbox Controller Stick Fix

A community fix for Xbox controller stick issues in Hades on macOS.

## The problem

Some Xbox controller users on macOS may experience incorrectly mapped or inverted analog stick axes when playing Hades.

## The solution

This fix replaces the SDL2 library bundled with Hades with a newer version compiled from the official SDL source code.

The replacement library is compiled for both Apple Silicon (`arm64`) and Intel (`x86_64`) Macs.

## What it does

- Builds SDL2 from source.
- Replaces the SDL2 binary bundled with Hades.
- Preserves the original library as a backup.
- Allows users to restore the original library.

## Disclaimer

This is an unofficial community fix. It is not affiliated with Supergiant Games or the SDL project.

The installation modifies files inside the Hades application bundle. Back up your files before proceeding.
