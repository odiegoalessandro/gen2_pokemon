# Gen 2 Pokémon for Gen 1

A Gen1Recomp content mod that ports Generation 2 Pokémon data into Pokémon Red, Blue, and Yellow by reading the player's imported Pokémon Gold dataset and converting it to the Generation 1 data model.

> **Status:** early development / proof of concept.  
> The Chikorita evolutionary line is currently playable and is being used to validate the conversion pipeline before expanding to the full Generation 2 Pokédex.

## Overview

The goal of this project is to make Pokémon #152–251 available in Generation 1 while preserving as much Generation 2 data and behavior as reasonably possible within the Gen1Recomp engine.

The mod does not replace the active game with Pokémon Gold. Instead, it runs on a Generation 1 game and reads Pokémon Gold through Gen1Recomp's imported dataset API:

```lua
local gold, reason = mod.datasets:open("gold")
```

The Gold dataset is read-only. Pokémon, moves, evolutions, sprites, and other required records are converted and registered into the active Generation 1 game at runtime.

## Current Status

| Feature | Status |
| --- | --- |
| Chikorita | Working |
| Bayleef | Working |
| Meganium | Working |
| Level-up evolution | Working |
| Gen 2 level-up learnsets | Working |
| Gen 2 battle sprites | Working |
| Gen 2 back sprites | Working |
| Gen 2 stats → Gen 1 stats | Working with compatibility policy |
| Gen 2 level moves → Gen 1 learnset | Working |
| Gen 2 growth-rate conversion | Working for currently tested rates |
| Gen 2 level evolutions → Gen 1 evolutions | Working |
| Missing move detection | Working |
| Automatic move import | Partially implemented |
| Synthesis | Working through Gen 1 `HEAL_EFFECT` compatibility mapping |
| Safeguard | Not implemented yet |
| TM/HM conversion | Not implemented yet |
| Dark type | Not implemented yet |
| Steel type | Not implemented yet |
| Friendship evolutions | Not implemented yet |
| Stat-based evolutions | Not implemented yet |
| Trade + held-item evolutions | Not implemented yet |
| Full #152–251 import | Not implemented yet |
| Full Pokédex/UI validation up to #251 | Not implemented yet |

### Current compatibility decisions

Generation 1 and Generation 2 use different data models. Some data therefore requires an explicit compatibility policy.

Currently:

- Generation 2 `specialAttack` is used as the Generation 1 `special` stat.
- Generation 2 `levelMoves` are split into Generation 1 `level1Moves` and `learnset`.
- `EVOLVE_LEVEL` is converted to the Generation 1 `LEVEL` evolution method.
- Generation 2 `into` is converted to Generation 1 `species`.
- Generation 2 sprite paths are resolved through the imported Gold dataset.
- Generation 2 battle back sprites use a `1x` scale to avoid the Generation 1 default back-sprite enlargement.
- `EFFECT_SYNTHESIS` is currently mapped to Generation 1 `HEAL_EFFECT`.
- Moves whose effects are not yet supported are excluded from the converted learnset rather than leaving invalid references.

These policies may change as support becomes more accurate.

## Requirements

### Gen1Recomp

This mod requires a recent Gen1Recomp build with Mod API 2 and imported dataset support.

The project is currently developed against the `dev` branch of Gen1Recomp.

### Generation 1 game

The mod runs on Generation 1:

- Pokémon Red
- Pokémon Blue
- Pokémon Yellow

Your Generation 1 game must already be imported and playable in Gen1Recomp.

### Pokémon Gold dataset

Pokémon Gold must also be imported into Gen1Recomp.

Gold is used only as a semantic data source. It is not the active game when this mod runs.

The mod does not include, download, or distribute ROM files. You must provide your own legally obtained game dumps.

### Other mods

There are currently no required mod dependencies.

```json
"dependencies": []
```

## Installation

### 1. Install and configure Gen1Recomp

Set up Gen1Recomp and import a supported Generation 1 game.

From a source checkout:

```bash
cd ~/gen1recomp
scripts/run.sh --launcher
```

### 2. Import Pokémon Gold

Open the Gen1Recomp launcher and import your Pokémon Gold ROM.

The mod requires the Gold semantic dataset to be available through:

```lua
mod.datasets:open("gold")
```

If Gold has not been imported, the mod will stop loading its content and log a warning.

### 3. Install the mod

Place the mod directory directly inside the Gen1Recomp `mods` directory:

```text
gen1recomp/
└── mods/
    └── gen2_pokemon/
        ├── manifest.json
        ├── main.lua
        ├── README.md
        └── src/
            ├── pokemon_converter.lua
            └── move_converter.lua
```

If installing from Git:

```bash
cd ~/gen1recomp/mods
git clone <repository-url> gen2_pokemon
```

Alternatively, copy the complete `gen2_pokemon` folder into:

```text
gen1recomp/mods/
```

The manifest must be located at:

```text
mods/gen2_pokemon/manifest.json
```

## Activating the Mod

Open the Gen1Recomp launcher:

```bash
cd ~/gen1recomp
scripts/run.sh --launcher
```

Open the Mods panel and locate:

```text
Gen 2 Pokemon for Gen 1
```

Make sure the mod is enabled for the Generation 1 game you want to launch.

The mod targets:

```json
"games": [
  "gen1"
]
```

This means it runs on Red, Blue, and Yellow.

Pokémon Gold does not need to be the active game. Gold only needs to have been imported so its dataset is available.

A successful boot should include a log similar to:

```text
loaded mod gen2_pokemon 0.1.0
```

## Current Gameplay Test

During the current development phase, the mod replaces the Oak's Lab starter gift with Chikorita.

Choosing one of the normal Kanto starters causes the received Pokémon to become:

```text
CHIKORITA Lv. 5
```

The Chikorita line currently supports:

```text
CHIKORITA
    ↓ Lv. 16
BAYLEEF
    ↓ Lv. 32
MEGANIUM
```

The starter replacement is a development/testing feature and is not necessarily intended to remain part of the final mod.

## How the Import Works

```text
Pokémon Gold imported dataset
            │
            ├── Pokémon records
            ├── Move records
            ├── Evolution records
            └── Generated sprites
            │
            ▼
     Conversion layer
            │
            ├── pokemon_converter.lua
            └── move_converter.lua
            │
            ▼
   Gen1Recomp content registries
            │
            ├── mod.content.pokemon
            ├── mod.content.moves
            └── other required registries
            │
            ▼
     Pokémon Red / Blue / Yellow
```

### Pokémon conversion

Examples:

```text
Generation 2            Generation 1

specialAttack       →   special
picSize             →   frontSize
levelMoves           →   level1Moves + learnset
EVOLVE_LEVEL         →   LEVEL
into                 →   species
```

### Move conversion

If a move already exists in Generation 1, the existing implementation is reused.

If the move only exists in Generation 2, it is loaded from Gold and passed through `move_converter.lua`.

Example:

```text
SYNTHESIS
    ↓
EFFECT_SYNTHESIS
    ↓
HEAL_EFFECT
```

If a move requires a Generation 2 mechanic that has not yet been implemented, it is currently rejected and removed from the converted learnset.

Example:

```text
SAFEGUARD
    ↓
EFFECT_SAFEGUARD
    ↓
not implemented yet
```

## Known Limitations

The current version should be considered experimental.

Major missing areas include:

- most Generation 2-only moves
- Generation 2-only move effects
- Dark and Steel type support
- complete Generation 2 type chart integration
- friendship evolution
- time-dependent evolution
- stat-comparison evolution
- trade evolutions involving held items
- complete TM/HM compatibility
- held items
- breeding-related data
- complete cries, icons, palettes, and Pokédex metadata
- encounters for Generation 2 species
- complete Pokédex UI testing beyond the currently imported species
- full save-game compatibility testing with all 251 Pokémon

## Development

Validate the mod:

```bash
python3 tools/modkit.py validate mods/gen2_pokemon --base imported
```

Lint the mod:

```bash
python3 tools/modkit.py lint mods/gen2_pokemon
```

Run Gen1Recomp:

```bash
scripts/run.sh --launcher
```

## Project Structure

```text
gen2_pokemon/
├── manifest.json
├── main.lua
├── README.md
└── src/
    ├── pokemon_converter.lua
    └── move_converter.lua
```

### `main.lua`

Coordinates the import process:

- loads converter modules
- opens the Gold dataset
- resolves move dependencies
- recursively resolves evolution dependencies
- registers converted Pokémon
- configures the current development starter test

### `pokemon_converter.lua`

Converts Generation 2 Pokémon records into Generation 1-compatible Pokémon records.

### `move_converter.lua`

Converts Generation 2-only moves into records compatible with the Generation 1 battle engine.

It also maps Generation 2 effects to existing Generation 1 effects when a compatible implementation exists.

## Roadmap

1. Stabilize the Chikorita family.
2. Implement Safeguard correctly.
3. Improve Generation 2 move-effect conversion.
4. Add the Cyndaquil family.
5. Add the Totodile family.
6. Generalize move dependency resolution.
7. Add Dark and Steel compatibility.
8. Support additional Generation 2 evolution methods.
9. Expand imports across Pokémon #152–251.
10. Validate Pokédex, save data, battles, evolution, and learnsets at full scale.

The long-term goal is to support all Generation 2 Pokémon in Generation 1 with a documented and predictable compatibility policy.

## Legal

This project does not contain Pokémon ROMs or distribute copyrighted ROM data.

Gen1Recomp imports data from ROM dumps supplied by the user. You are responsible for providing your own copies of the required games.

No ROM download links are provided by this project.
