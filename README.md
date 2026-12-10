# o-glow-classic

Original oGlow addon, maintained for current WoW Classic clients. This addon is a continuation of the great work of Haste.

oGlowClassic will light up your items, by adding a quality border to them. It will only display this border for common quality items and above.

The quality border pipes cover:

* Bags, including Blizzard's combined backpack
* Player bank
* Character and inspect equipment
* Mail, merchant, and trade frames
* Professions and loot

Baganator, Bagnon, and Bagnonium item buttons have optional integration. Bagnon and Bagnonium bank buttons follow the bank pipe setting. Guild bank, character fly-out, and void storage have no dedicated pipe.

See the [changelog](CHANGELOG.md) for 0.3.19 changes and their validation status.

## Packaging

Use the helper script to create one validated ZIP per supported live client:

```
./package.sh           # builds Era, TBC Anniversary, MoP, and Forever zips into dist/
./package.sh era       # build only the Era package
./package.sh tbc       # build only the TBC Anniversary package
./package.sh mop       # build only the MoP package
./package.sh forever   # build only the WoW Forever package
```

Outputs are written to `dist/oGlowClassic-<addon-version>-<variant>.zip`. Version `0.3.19` produces the following packages.

* `oGlowClassic-0.3.19-era.zip` for Classic Era 1.15.9.70576 (Interface `11509`)
* `oGlowClassic-0.3.19-tbc.zip` for TBC Anniversary 2.5.6.70577 (Interface `20506`)
* `oGlowClassic-0.3.19-mop.zip` for MoP Classic 5.5.4.71089 (Interface `50504`)
* `oGlowClassic-0.3.19-forever.zip` for WoW Forever 1.60.1.71139 (Interface `16001`)

Blizzard's live version manifests reported these builds in every listed region on 2026-11-28. [Classic Era](https://us.version.battle.net/v2/products/wow_classic_era/versions) · [TBC Anniversary](https://us.version.battle.net/v2/products/wow_anniversary/versions) · [MoP Classic](https://us.version.battle.net/v2/products/wow_classic/versions) · [WoW Forever](https://us.version.battle.net/v2/products/wowf/versions)

In-client regression checks for these packages are pending.

Each ZIP contains only the `oGlowClassic/` addon directory and a TOC with exactly its target Interface value. The script fails if that post-build validation does not pass.
Markdown documentation is excluded from the ZIPs.

## Publishing on GitHub

Set the addon's TOC version and commit the release changes. Push a matching version tag to build and attach the four ZIPs to a GitHub Release. For example, for version `0.3.20`:

```sh
git tag v0.3.20
git push origin v0.3.20
```

The workflow builds the tagged commit and checks that the tag matches the TOC version. The ZIPs appear under **Assets** on the release. The workflow then submits those same ZIPs to CurseForge project `504626` using the `CF_API_TOKEN` repository secret.

To submit an existing GitHub release to CurseForge, open **Actions → Publish addon ZIPs → Run workflow** and enter its release tag. If an upload fails, rerun the failed jobs so the workflow only retries the affected variants.
