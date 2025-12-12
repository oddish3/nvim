# Markdown Insert Lag Investigation

Running notes for tracking the Markdown-only insert lag. Please jot results directly in this doc as you test.

## What I saw in config
- Completion: `saghen/blink.cmp` enabled via `utils.cmp.is_cmp_enabled()`; Markdown adds `pandoc_references` + `lsp` + `snippets` + `path` + `buffer`.
- Snippets: `LuaSnip` loads autosnippets with `luasnip-latex-snippets.nvim` (Treesitter-backed math detection) for Markdown/LaTeX; custom snippet loaders live in `LuaSnip/markdown/*`.
- Blink filtering: `transform_items` (see `lua/plugins/mode/base.lua`) runs math-zone detection and may re-run Treesitter parse when in math; it also filters pandoc citations by the text before the cursor.
- Renderers: `render-markdown.nvim` disables its own completion integration (`blink = { enabled = false }`), so the lag is likely from blink/snippets rather than rendering.
- To disable LaTeX snippets safely: set env `NVIM_DISABLE_LATEX_SNIPPETS=1` (or `vim.g.disable_latex_snippets = true` before startup). User snippets from `LuaSnip/` still load either way.
- To disable the blink snippets source only for Markdown: set `vim.g.disable_md_snippet_source = true` before startup (or `:let g:disable_md_snippet_source = v:true` then restart). Markdown sources become `{pandoc_references, lsp, path, buffer}`.
- To disable Pandoc source in Markdown: set `vim.g.disable_md_pandoc_source = true` before startup.
- To bypass the blink `transform_items` logic (math-zone parsing + citation filtering): set `vim.g.disable_md_transform_items = true` before startup.
- Obsidian sources now only show near `[[` or `#` (configurable in `lua/plugins/mode/base.lua`). Set `vim.g.disable_md_obs_source = true` to drop them entirely for testing.
- Obsidian completion is enabled with `min_chars = 1` in `lua/plugins/mode/base.lua`, so as soon as you type one character after `[[` or `#` it runs `search.find_notes_async` (ripgrep over the vault) on every keystroke. That could explain Markdown-only lag when the plugin is on; try raising `min_chars` to 2–3 or disabling Obsidian completion to confirm.
- To disable Obsidian cmp integration globally (removes `obsidian*` sources and may stop lag): set `vim.g.disable_obsidian_cmp = true` (or env `NVIM_DISABLE_OBSIDIAN_CMP=1`) before startup.

## Quick experiments (fill results)
Update the Result column after each run. Focus on insert-mode latency in `.md` vs `.txt`.

| Experiment | How to toggle | Result (`md` vs `txt`) |
| --- | --- | --- |
| 2. Baseline (current setup) | Normal start | lag | 
| 2. Disable `luasnip-latex-snippets` only | `:Lazy disable luasnip-latex-snippets.nvim` → restart | lag |
| 3. Disable all of `LuaSnip` | `:Lazy disable LuaSnip` → restart |  |
| 4. Blink on, snippets source off | Start normally, then `:lua require('blink.cmp').setup({ sources = { default = { 'path', 'buffer' } } })` and reopen the file |  |
| 5. Blink on, only snippets | Start normally, then `:lua require('blink.cmp').setup({ sources = { default = { 'snippets' } } })` |  |
| 6. Obsidian completion off (plugin still on) | Set Obsidian opts `completion = { blink = false, nvim_cmp = false }` → restart |  |
| 7. Obsidian completion `min_chars = 3` | In Obsidian opts set `completion = { min_chars = 3 }` (or higher) → restart |  |

Notes:
- If a `:Lazy disable …` change fixes lag, re-enable with `:Lazy enable …` and restart to confirm.
- For Experiments 4–5, run after entering a buffer; if blink complains about being already set up, restart and make the change earlier in your config for a retest.

## Next suspects (if above isolates the issue)
- If experiments 2–3 help: focus on `luasnip-latex-snippets` Treesitter math filtering or autosnippets firing in Markdown.
- If experiments 4–5 implicate snippets inside blink: try disabling `transform_items` math handling in `lua/plugins/mode/base.lua` or remove `pandoc_references` for Markdown to see if that changes latency.
- If none help: profile with `:lua vim.cmd('profile start /tmp/nvim.profile | profile func * | profile file *')` in a short session and stop with `:profile stop`, then inspect the hottest functions.


This can be added to change obsidian sources being loaded:
- -- Obsidian cmp sources are provided by obsidian.nvim via nvim-cmp
    491 +				{ id = "obsidian", module = "obsidian" },
    492 +				{ id = "obsidian_tags", module = "obsidian" },
    493 +				{ id = "obsidian_new", module = "obsidian" },
    494  			}
        ⋮
    522
    523 +			-- Gate Obsidian sources behind wiki/tag triggers to reduce work
    524 +			local function obsidian_should_show(ctx)
    525 +				local col = ctx.cursor[2]
    526 +				local line = ctx.cursor[1] - 1
    527 +				local line_text = vim.api.nvim_buf_get_lines(0, line, line + 1, false)[1] or ""
    528 +				local before = string.sub(line_text, 1, col)
    529 +				local near_link = before:match("%[%[$") ~= nil
    530 +				local near_tag = before:match("#[%w_%-%/]*$") ~= nil
    531 +				return near_link or near_tag
    532 +			end
    533 +
    534 +			for _, id in ipairs({ "obsidian", "obsidian_tags", "obsidian_new" }) do
    535 +				if provider_overrides[id] then
    536 +					provider_overrides[id] = vim.tbl_deep_extend("force", provider_overrides[id], {
    537 +						opts = { trigger_characters = { "[", "#" }, should_show_items = obsidian_should_show },
    538 +						score_offset = 900,
    539 +					})
    540 +				end
    541 +			end
    542 +
    543  			-- Markdown sources can drop snippets for lag testing via global flag:

• Explored
  └ Read base.lua

• Edited lua/plugins/mode/base.lua (+18 -0)
    640
    641 +						-- =============================================
    642 +						-- LOGIC 3: Obsidian sources only near [[ or #
    643 +						-- =============================================
    644 +						if vim.tbl_contains({ "obsidian", "obsidian_tags", "obsidian_new" }, item.source_id) then
    645 +							if vim.g.disable_md_obs_source then
    646 +								return false
    647 +							end
    648 +							local col2 = ctx.cursor[2]
    649 +							local line2 = ctx.cursor[1] - 1
    650 +							local line_text2 = vim.api.nvim_buf_get_lines(0, line2, line2 + 1, false)[1] or ""
    651 +							local before = string.sub(line_text2, 1, col2)
    652 +							local near_link = before:match("%[%[$") ~= nil
    653 +							local near_tag = before:match("#[%w_%-%/]*$") ~= nil
    654 +							if not (near_link or near_tag) then
    655 +								return false
    656 +							end
    657 +						end
    658 +
    659  						return true
- Obsidian sources now only show near `[[` or `#` (configurable in `lua/plugins/mode/base.lua`). Set `vim.g.disable_md_obs_source = true` to drop them entirely for testing.
- To disable Obsidian cmp integration globally (removes `obsidian*` sources and may stop lag): set `vim.g.disable_obsidian_cmp = true` (or env `NVIM_DISABLE_OBSIDIAN_CMP=1`) before startup.
if not vim.g.disable_obsidian_cmp then
    497 +				-- Obsidian cmp sources are provided by obsidian.nvim via nvim-cmp
    498 +				table.insert(compat_specs, { id = "obsidian", module = "obsidian" })
    499 +				table.insert(compat_specs, { id = "obsidian_tags", module = "obsidian" })
    500 +				table.insert(compat_specs, { id = "obsidian_new", module = "obsidian" })
    501 +			end
    completion = {
    192 +				-- Allow disabling Obsidian's cmp source if it causes lag
    193 +				nvim_cmp = not vim.g.disable_obsidian_cmp,
    194 +			},
 Edited lua/plugins/mode/base.lua (+9 -7)
    529
    530 -			-- Gate Obsidian sources behind wiki/tag triggers to reduce work
    530 +			local function obsidian_enabled()
    531 +				return not vim.g.disable_obsidian_cmp
    532 +			end
    533 +
    534  			local function obsidian_should_show(ctx)
        ⋮
    544  			for _, id in ipairs({ "obsidian", "obsidian_tags", "obsidian_new" }) do
    542 -				if provider_overrides[id] then
    543 -					provider_overrides[id] = vim.tbl_deep_extend("force", provider_overrides[id], {
    544 -						opts = { trigger_characters = { "[", "#" }, should_show_items = obsidian_should_show },
    545 -						score_offset = 900,
    546 -					})
    547 -				end
    545 +				provider_overrides[id] = vim.tbl_deep_extend("force", provider_overrides[id] or { name = id }, {
    546 +					opts = { trigger_characters = { "[", "#" }, should_show_items = obsidian_should_show },
    547 +					enabled = obsidian_enabled,
    548 +					score_offset = 900,
    549 +				})
    550  			end

• I'm updating sources_to_remove to include disabling obsidian CMP when the related global flag is set, ensuring sources adjust dynamically.

• Edited lua/plugins/mode/base.lua (+3 -0)
    581  			end
    582 +			if vim.g.disable_obsidian_cmp then
    583 +				vim.list_extend(sources_to_remove, { "obsidian", "obsidian_tags", "obsidian_new" })
    584 +			end
    585

• Planning to extend transform_items to also check disable_obsidian_cmp alongside disable_md_obs_source for proper gating of obsidian sources. I'll locate the transform logic around line 610 and add the additional condition with a small patch.

• Edited lua/plugins/mode/base.lua (+1 -1)
    656  						if vim.tbl_contains({ "obsidian", "obsidian_tags", "obsidian_new" }, item.source_id) then
    657 -							if vim.g.disable_md_obs_source then
    657 +							if vim.g.disable_md_obs_source or vim.g.disable_obsidian_cmp then
    658  								return false





















