# 3D Roleplay for FiveM

One resource combining the /me, /do and dice features from 3dme-esx, 3ddo-esx and 3ddice-esx.

## Installation

Place this repository in your server's resources directory as `3d-roleplay` and add `ensure 3d-roleplay` to server.cfg. Start your framework and chat resource before it. Remove the old three resources from server.cfg to avoid duplicate commands. No SQL import or oxmysql dependency is required.

## Commands

- `/me waves hello` displays an action above the player and in nearby chat.
- `/do The door is open` displays a scene description.
- `/roll [dice] [sides]` rolls dice, defaulting to 2d6. `/zarat` is an alias.

Edit config.lua for range, duration in milliseconds, dice limits and command names.

## Framework and OneSync

The server detects ESX (es_extended) or QBCore (qb-core) when a command is used and obtains the character name from the running framework. If neither is available, it uses the FiveM player name. Set Config.Framework to 'esx', 'qb' or 'standalone' to override auto detection. ESX takes priority when both are running.

The server reads the onesync convar automatically. Legacy and Infinity use server positions and routing buckets when positions are available. With OneSync off or unavailable positions, clients check streamed player positions for proximity. Text is only displayed for streamed players. Configure OneSync on your server as usual.

## Credits

Based on the original 3dme and 3ddo resources credited to Mart475 / Universal Development and Elio, and RollDice credited to SpecialStos. Original repositories

- https://github.com/Gold14567/3dme-esx
- https://github.com/Gold14567/3ddo-esx
- https://github.com/Gold14567/3ddice-esx
