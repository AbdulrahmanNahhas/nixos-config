# Shadow desktop actions

- [catalog.json](plugins/shadow-actions/catalog.json) defines action IDs, labels,
  glyphs, search aliases, argument arrays and confirmation flags.
- [The Noctalia plugin](plugins/shadow-actions/plugin.toml) handles discovery
  and navigation. [Fish commands](commands/main.fish) own execution and
  confirmation. Pass stable action IDs as arguments and keep query text out of
  command construction.
- Keep the empty app launcher clean. Rank action titles and intentional
  aliases ahead of categories. Use a short label and a relevant glyph.
- Validate the manifest with `noctalia plugins lint home/desktop/menu/plugins`.
  Run `fish --no-config home/desktop/menu/tests/desktop.fish` with `jq`,
  `noctalia` and Python with `tomli-w` available on `PATH`. Set
  `SHADOW_TOML_PYTHON` to select the interpreter if needed.
  Live validation follows the [repository rules](../../../AGENTS.md).
