# ludus pack

The mod pack for **ludus**, the Minecraft server at `mc.monstrouscreatures.com` (NeoForge 1.21.1).
Published at `https://packs.monstrouscreatures.com/ludus-modpack-latest.mrpack` by GitHub Pages; every release also at `ludus-modpack-<versionId>.mrpack`.

Based on *Erevos Modpack Officiel* 1.2.006 (original sha256 `2864719ad375c86b5769777febc42fec367475a820ad31fc749af30b1648779a`).
Changed from it: the name and version (`pack/modrinth.index.json`), and `overrides/servers.dat` removed.

## Layout
- `pack/modrinth.index.json` - the mod list: each mod is downloaded from Modrinth's CDN and checked against its sha512.
- `pack/overrides/` - configs, KubeJS scripts and the one embedded jar, copied into every instance as is.
- `releases/` - every released pack, committed once and never rebuilt, so its sha256 never changes; `<versionId>-changes.md` beside each.
- `LATEST` - the release `ludus-modpack-latest.mrpack` serves.
- `build.sh` - `bash build.sh release` makes a release from `pack/` (locally, never in CI); `bash build.sh` (the workflow) publishes `releases/` and `latest`.

## Change the pack (Forum F-086)
1. Edit `pack/`; bump `versionId` (`1.2.006-ludus.3`, ...).
2. `bash build.sh release`; write `releases/<versionId>-changes.md`; commit and push. The new release is live at its own URL; `latest` does not move.
3. On Catacombs, import the **versioned** URL and deploy (Catacombs `docs/ludus.md`).
4. Only when ludus is `READY` on it: set `LATEST` to the new versionId, commit, push. Players: Prism -> Update Pack.
