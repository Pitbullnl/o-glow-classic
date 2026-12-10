# Changelog

## 0.3.20 - 2026-12-10

- Refresh visible Blizzard bag borders after inventory changes so moved and sorted items leave their old slots clear.
- Recheck visible Baganator item buttons after inventory changes to catch recycled slots that skip the usual item update hook.
- Refresh Bagnon and Bagnonium borders when BagBrother redraws a slot border, including lock and unlock updates.

## 0.3.19 - 2026-11-28

- Included the Baganator slot refresh fix. Quality borders now refresh after Baganator updates a slot, including when the slot becomes empty.
- Updated the live package targets to MoP Classic 5.5.4.71089 (Interface `50504`) and WoW Forever 1.60.1.71139 (Interface `16001`). [MoP Classic manifest](https://us.version.battle.net/v2/products/wow_classic/versions) · [WoW Forever manifest](https://us.version.battle.net/v2/products/wowf/versions)
- Verified the Classic Era 1.15.9.70576 and TBC Anniversary 2.5.6.70577 targets against Blizzard's live manifests. [Classic Era manifest](https://us.version.battle.net/v2/products/wow_classic_era/versions) · [TBC Anniversary manifest](https://us.version.battle.net/v2/products/wow_anniversary/versions)
- All four packages pass archive validation. In-client regression checks are pending.

## 0.3.18 - 2026-11-07

- Pre-release check on 2026-11-09: Blizzard's live manifests list [Era 1.15.9.70576](https://us.version.battle.net/wow_classic_era/versions), [TBC Anniversary 2.5.6.70577](https://us.version.battle.net/wow_anniversary/versions), and [MoP Classic 5.5.4.70631](https://us.version.battle.net/wow_classic/versions) in all listed regions. Recorded these exact build targets; patch versions and Interfaces `11509`, `20506`, and `50504` remain unchanged. Addon version remains 0.3.18; in-client regression checks are pending.
- Updated the Forever package target to release build 1.60.1.70790, the [latest listed build](https://theforeverera.com/en/builds) as of 2026-11-07.
- Retained Interface `16001`, which is also used by this release build, and removed beta wording from the current packaging instructions.
- This update changes release metadata only. In-client verification on build 70790 is pending; the earlier gameplay validation below applies to 0.3.17.

## 0.3.17 - 2026-09-26

### New and improved

- Added quality borders to pooled item buttons in Blizzard's combined backpack and modern individual bag frames.
- Added modern player bank support for pooled bank tab buttons, including item changes and empty slots.
- Added modern loot frame support for visible, recycled item buttons.
- Updated mail borders when inbox contents change, when the mail UI loads, and when attachments are removed.
- Added modern profession output and reagent borders while retaining the older trade skill frame path.
- Added optional Bagnon and Bagnonium integration. Their inventory buttons use the bags pipe; their bank buttons use the bank pipe. Cached items use the addon's stored item data. Live inventory slots are rechecked after bag updates so borders clear when items move away.
- Fixed Fizzle detection so merely having Fizzle installed does not disable character and inspect borders.

### Support status

| Client | Package target | Status of 0.3.17 changes |
| --- | --- | --- |
| Classic Era 1.15.9 | `era`, Interface `11509` | Builds and mocked legacy paths pass; in-client regression check pending. |
| TBC Anniversary 2.5.6 | `tbc`, Interface `20506` | Builds and mocked legacy paths pass; in-client regression check pending. |
| MoP Classic 5.5.4 | `mop`, Interface `50504` | Builds and mocked legacy paths pass; in-client regression check pending. |
| WoW Forever beta 1.60.1 | `forever`, Interface `16001` | Combined bags confirmed working by the user. Bank, loot, mail, professions, and optional addon frames still need in-client checks. |

The addon has pipes for bags, player bank, character equipment, inspect equipment, mail, merchant, trade, professions, and loot. Baganator support was already present. Merchant and trade retain their existing frame paths. Guild bank, character fly-out, and void storage do not have dedicated pipes. BetterBags does not have an integration yet.

Local checks passed for modern bags, bank, loot, mail, professions, Bagnon, and legacy bank and profession behavior. All four packages build. These checks do not establish in-client behavior for the pending views or other client versions.

## 0.3.16

- Added a WoW Forever beta package target alongside Era, TBC Anniversary, and MoP Classic.
- Guarded legacy UI hooks and made loot frame handling safer when older frame functions are absent.
