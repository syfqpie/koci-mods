# Registry entries

Staging copy of the entries for the [Ragnarok Offline mod registry](https://github.com/Flux159/ragnarokoffline.app/blob/main/docs/MOD_REGISTRY.md). Each is a "source entry": a pointer to this repository's GitHub Releases, plus an icon. The mods themselves stay in `mods/`.

Nothing here is read by the app or the release workflow. To list the mods:

1. Publish a GitHub Release with a plain, increasing tag such as `v0.1.0` (not `v0.0.5/atcommands`). The workflow attaches `koci-atcommands.zip`, `koci-stat-cap.zip` and `koci-new-char.zip` to it. Make it a full release, not a draft or pre-release.
2. Fork `Flux159/ragnarokoffline.app` and copy `registry/mods/*` from here into its `registry/mods/`.
3. Run `python3 scripts/mod-index.py` there and commit the regenerated `registry/index.json`.
4. Open a pull request.

The registry takes the version from each release's own `mod.json`, so entries here have no `version`. When changing a mod, bump its `version` and publish a new release with a higher tag.
