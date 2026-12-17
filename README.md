# Fleurs Vanilla Boss Health Bar

[Subscribe to Fleurs Vanilla Boss Health Bar on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3857535700)

*Dum spiro, spero.* — While I breathe, I hope.

A hairline crack runs through the Bone Dragon's skull. A warning lamp quickens in Dreadwing's cockpit. Beneath the Heart of Ruin, the last quarter of the bar beats like a pulse.

**Fleurs Vanilla Boss Health Bar** brings ten animated designs to the original Starbound encounters in Asterbound. Each sits at the foot of the screen and bears the monster's own name. The artwork changes with the fight; combat, loot, missions and health pools remain untouched.

![Erchius Horror with its crystalline eye and violet health bar](docs/erchius-horror.png)

## Acknowledgements

**yLinKis** drew all the artwork for these ten designs. Our heartfelt thanks for giving each foe a character of its own, down to the last crack in the bone and the faintest flicker of a lamp.

## Installation

Version **0.21.0** requires both:

- **[Asterbound](https://github.com/ErodeesFleurs/Asterbound) 0.1.6.2** or later. The original Starbound client alone cannot run this mod. [Download the latest Asterbound release](https://github.com/ErodeesFleurs/Asterbound/releases/latest).
- **[Fleurs Boss Health Bar Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3857535571) 0.31.0** or later (`fleurs_boss_health_bar_framework`)

**Steam Workshop:** Subscribe to both the framework and the vanilla bars, then restart Asterbound.

**Manual installation:** Place both mod folders or their `.pak` files in the Asterbound `mods` directory. Update the pair together, then restart the game completely. On Linux, an unpacked installation normally looks like this:

```text
~/.local/share/asterbound/mods/
├── fleurs-boss-health-bar-framework/
└── fleurs-vanilla-boss-health-bar/
```

### When the bar appears

The encounter gives the signal. All eleven monster types use `activation: native`, so the framework adds no adapter to their scripts. A boss may wait for the last line of dialogue before revealing its bar, or display it as soon as its behaviour begins. When the boss changes from `Special` to `None`, the bar disappears.

There is no extra distance or camera check. In multiplayer, another player may start the fight while the boss is still off your screen. Unregistered `Special` bosses keep the framework's common bar. Ordinary target bars are unaffected.

## A field guide to the ten designs

Kluex Avatar and its statue share a design, hence eleven registrations for ten bars.

| Encounter | What to watch for | Monster type | Style |
| --- | --- | --- | --- |
| Erchius Horror | The eye blinks. A blow lights the crystal facets. | `crystalboss` | `fleurs:erchius` |
| Ixodoom | The shell splinters and reforms over the red flesh beneath. | `spiderboss` | `fleurs:ixodoom` |
| Asra Nox | Orange badges mark the shield; sparks herald its fall. | `cultistboss` | `fleurs:nox` |
| Kluex Avatar | The gem changes colour and the runes flare as the elements turn. | `kluexboss`, `kluexbossstatue` | `fleurs:kluex` |
| Big Ape | The monitors flicker as each new stage begins. | `apeboss` | `fleurs:apeboss` |
| Bone Dragon | The skull cracks, then breaks. Each fresh fracture flashes. | `dragonboss` | `fleurs:dragonboss` |
| Heart of Ruin | The eye blinks and begins to pulse at 25% health or below. | `eyeboss` | `fleurs:ruin` |
| Dreadwing | The cockpit lamps alternate ever faster as the battle wears on. | `penguinUfo` | `fleurs:dreadwing` |
| Shockhopper MK I | Arcs leap between the electrodes. A surge marks each higher phase. | `robotboss` | `fleurs:shockhopper` |
| The Swansong | A flame stirs in the core when the final form awakens. | `swansong` | `fleurs:swansong` |

## Of shells, shields and second lives

### Ixodoom

![Ixodoom's shell and health rails](docs/ixodoom.png)

The pale shell and red flesh share a pair of rails. Read the shell as an estimate of the armour left to break, not as a second health pool. The red bar is full at 95% health and above.

| Shell | Full at | Broken at |
| --- | ---: | ---: |
| First shell | 100% | 95% |
| First regrowth | 65% | 58% |
| Second regrowth | 25% | 15% |

Between these intervals the shell is absent. An active `vulnerability` effect always reveals the flesh, even within an armour interval. When the shell grows back, the previous damage trail clears.

### Asra Nox

![Asra Nox's sword, wings and shield indicators](docs/asra-nox.png)

The orange badges above the sword and wings answer one question: **is the shield still up?** They follow `cultistshield` immediately. Sparks may linger after the shield breaks, but the badges vanish at once.

### The Swansong

The first health pool can fall below half without kindling the flame. The Swansong must first exhaust that pool and recharge. The bar follows `maxhealthreduction` through the final attack sequence, even at full health after the recharge. Only when the effect cannot be read does the bar use the 50% threshold. A known inactive effect keeps the first form.

## Notes for mod authors

The artwork follows synchronised encounter state wherever available:

- **Kluex Avatar:** `colorState` selects fire (`yellow`) or ice (`blue`). These take precedence over the ordinary designs, which change at 50% health.
- **Big Ape and Bone Dragon:** `stage` selects the artwork. Big Ape uses `stage1` through `stage4`. Without a recognised tag, the dragon's skull changes at two thirds and one third health.
- **Dreadwing and Shockhopper:** `phase` governs the warning lamps and electrical arcs. If the tag is unavailable or unknown, Dreadwing uses thresholds of 80% and 40%; Shockhopper uses 80%, 50% and 25%.

### Altering the artwork

The styles in [`registry.config.patch`](interface/bossbar/registry.config.patch) inherit from `fleurs:vanilla`. Use the namespaced style IDs in the field guide when updating older patches. The `vanilla:*` registration keys have not changed. The ten designs share one [presentation script](scripts/fleurs/vanilla_boss_healthbar/presentation.lua).

Each design uses a 320-pixel-wide canvas, a 0.06-second smoothing time constant and a fading damage trail. The fill, trail and Ixodoom's shell skip three transparent columns at either end of the source artwork.

Read `track` as four horizontal positions in artwork pixels: the left edge, two inner stops and the right edge. Where an ornament has openings, `fillUnderOverlay` keeps the halves joined beneath it until health reaches zero. Only the outer edges retreat. If you move the stops, check the result at 1% health as well as at full strength.

## Licence

The source code and configuration files of **Fleurs Vanilla Boss Health Bar** are free software. You may redistribute and modify them under the terms of the [GNU General Public License](LICENSE) as published by the Free Software Foundation, either version 3 of the License or, at your option, any later version (`GPL-3.0-or-later`).

This licence covers only the code and configuration. It grants no rights to the artwork by **yLinKis** or to screenshots. To reuse or redistribute those images, obtain separate permission from the respective rights holders.
