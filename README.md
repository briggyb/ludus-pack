# ludus pack

The mod pack for **ludus**, the Minecraft server at `mc.monstrouscreatures.com` (NeoForge 1.21.1).
Published at `https://packs.monstrouscreatures.com/ludus-modpack-latest.mrpack` by GitHub Pages on every push to `main`.

Based on *Erevos Modpack Officiel* 1.2.006 (original sha256 `2864719ad375c86b5769777febc42fec367475a820ad31fc749af30b1648779a`).
Changed from it: the name and version (`pack/modrinth.index.json`), and `overrides/servers.dat` removed.

## Layout
- `pack/modrinth.index.json` - the mod list: each mod is downloaded from Modrinth's CDN and checked against its sha512.
- `pack/overrides/` - configs, KubeJS scripts and the one embedded jar, copied into every instance as is.
- `build.sh` - zips `pack/` into the `.mrpack`; the workflow runs it.

## Change the pack
1. Edit `pack/` (remove a mod: delete its entry from `files` in the index, and its configs if you like).
2. Bump `versionId` in the index - every release gets a new one (`1.2.006-ludus.2`, ...).
3. Commit and push. Pages publishes in a minute or two; `index.html` shows the new sha256.
4. On Catacombs, import the new pack and deploy (Catacombs `docs/ludus.md`). Players: Prism -> Update Pack.
   Until the server runs the same version, players on the newer pack may be refused.
