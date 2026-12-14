# Balance Pass Notes (Day 29)

Summary of adjustments made during the Day 29 balance pass and bug fixes. Values are approximate and based on typical early-to-mid game play; further tuning is expected after real playtests.

## Early Combat
- **Gelblob**: HP raised from 12 → 16. Damage cooldown reduced from 1.2s → 1.0s. Still an easy early enemy but requires a couple more hits.
- **Hide armor set**: Defense increased (Cap 1→2, Tunic 2→3, Leggings 1→2). Full set + charm now provides meaningful reduction against early contact damage.
- **Early tools**: Durability (uses) increased (most 40 → 60, Shortblade 50 → 70) so they last longer while exploring.

## Magic
- **Mana regeneration**: Slowed from 8/s → 5/s. Sparkstaff still costs 15 mana; forces more deliberate casting while still regenerating reasonably between fights.

## Bosses
| Boss       | Old HP | New HP | Contact Damage (P1 / later) |
|------------|--------|--------|-----------------------------|
| Gloomseer  | 180    | 200    | 6/10 → 5/8                 |
| Embermaw   | 320    | 280    | 8/14 → 7/12                |
| Cogmaw     | 450    | 400    | 6/10/14 → 5/8/12           |

Phase thresholds scaled proportionally. Projectile damage from bosses left largely unchanged so kiting remains the primary skill.

## Bug Fixes
- **Projectiles** (pointed_arrow, sparkbolt): Previously only punched gelblobs. Now punch any entity so they correctly damage bosses and other future mobs.
- **UI HUD globalstep**: Early `return` when a player lacked HUD data skipped remaining players. Changed to skip only that player.

## Recommendations for Future Playtests
- Watch gelblob density during Gloomtide; may need spawn-rate or HP tweaks.
- Boss fight length with early gear vs. hardmode tools.
- Mana economy once more magic weapons exist.
- Defense scaling once higher-tier armor is added.

All changes keep original names, visuals, and design language.
