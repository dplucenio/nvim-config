# Neovim configuration

This configuration uses **Neovim 0.12.5**, adopted on 2026-09-10.
Run `nv` to open the current configuration at `~/.config/nv12`, a normal checkout
of `master`. The Mason setup was adopted on 2026-09-14; the separate `nv-ls`
launcher and trial worktree have been retired.

The restored Neovim 0.11 configuration is preserved at tag
`neovim-0.11-baseline` (checkpoint `24b535c`). The old directory `~/.config/nv10`
is retained as an inactive local copy on `legacy/neovim-0.11`. The `nv11` launcher
has been retired. `NVIM_APPNAME=nv12` selects the current configuration and its
own plugin, parser, cache, and state directories.

`bin/nv` sets `NVIM_APPNAME=nv12` and launches
`~/.local/opt/nvim-0.12.5/bin/nvim`; `~/.local/bin/nv` links to that script.
The script is tracked in Git; the downloaded Neovim executable and runtime are
installed separately. The shell defaults `EDITOR` and `GIT_EDITOR` select `nv`.
`NVIM_APPNAME` is set only by the launcher, so it needs no global shell export.
Open a new terminal after changing those defaults. The command name can remain
`nv` when updating the executable path in the launcher for future Neovim versions.
The binary and runtime came from the official Linux x86-64 archive, verified
against GitHub's published SHA-256. This installation does not need FUSE.
It is a manual installation: future Neovim updates require a new archive and
an updated launcher path.

## Plugin updates and recovery

In `:Lazy`, press `U` to update the installed plugins. Review changes to
`lazy-lock.json` and keep it in Git. It records revisions for `:Lazy restore`
while allowing future updates. The separate plugin option `pin = true` skips
updates.

The tablet's local Termux configuration skips Mason, its LSP adapter,
nvim-jdtls and Markdown preview. Keep their entries for desktop restores.
Using `cond` on `mason-lspconfig.nvim` lets Lazy retain the nested `mason.nvim`
entry on Termux. Restart `nv` after changing the configuration or recovering
the lockfile so the next update uses the new settings and revisions.

If an update fails at `lazy/manage/lock.lua:28`, check the plugin checkouts
under `~/.local/share/nv12/lazy/`. A detached HEAD is normal. In that case
Lazy needs a branch name from the plugin spec or Git's `origin/HEAD`. A
checkout missing both can break updates on any platform. Let Lazy clone
plugins on a new machine.

In the affected plugin directory, check `git config --get-all remote.origin.fetch`
and `git symbolic-ref refs/remotes/origin/HEAD`. If both are missing, find
the default branch with `git ls-remote --symref origin HEAD`. Substitute that
branch for `main` below. These commands keep the checked-out commit.

```sh
git remote set-branches --add origin main
git fetch origin
git remote set-head origin main
```

If the failed write emptied `lazy-lock.json`, recover the last valid copy
from a backup or Git before restarting `nv`. Use `:Lazy restore` to return to
those revisions or `:Lazy update` to update them.

## Language servers

`lua/plugins/mason.lua` installs the 13 existing standard language servers:
`clangd`, `neocmake`, `gopls`, `lua_ls`, `jsonls`, `yamlls`, `pylsp`, `marksman`,
`terraformls`, `rust_analyzer`, `vtsls`, `kotlin_lsp`, and `jdtls`.
These are Neovim configuration names; Mason translates them to package names.
`automatic_enable = false` keeps startup and settings in `lua/plugins/lsp.lua`
and Java's `after/ftplugin/java.lua` using nvim-jdtls. The custom SimKit server
continues to use the separately installed `simkit lsp` command.

Kotlin now inherits nvim-lspconfig's `intellij-server --stdio` command, matching
the current Mason package for the same official JetBrains Kotlin LSP project.
Node/npm, Go, Python with venv/pip, Java 21 or newer, and Rust with `rust-src`
are installed as runtime and development prerequisites.

Mason installs servers under `~/.local/share/nv12/mason`.
Use `:Mason`, `:checkhealth mason`, and `:checkhealth vim.lsp` to inspect them.
To list clients attached to the current buffer, run
`:lua vim.print(vim.lsp.get_clients({ bufnr = 0 }))`.
`lazy-lock.json` records plugin revisions, including Mason's. Mason manages
language-server versions separately. No custom server version pins are configured.
The installation list installs missing servers; existing servers are updated
deliberately through Mason. `:MasonUpdate` refreshes the package catalogue.

Java starts when a Java buffer opens. Its workspace cache currently uses the
project directory's basename, so equally named Java worktrees can share a cache;
revisit this before using Java across those worktrees. SimKit is installed and
updated separately. A server attaching does not mean its project import or
indexing has finished.

Isolated smoke checks passed for all 13 managed servers and SimKit: each attached
and answered a document-symbol request. Java returned its test class through a
single nvim-jdtls client; all three SimKit filetypes attached successfully.
Kotlin was also used interactively in a large Gradle project before adoption.
The isolated checks do not cover every project's imports, indexing, or completion.

## Dependencies

- Git, a C compiler and Make, curl, unzip, tar, ripgrep, and fd (`fdfind` on Ubuntu).
- Tree-sitter CLI 0.26.1 or newer. This setup uses the official 0.27.0 binary at
  `~/.local/opt/tree-sitter-0.27.0/bin/tree-sitter`, linked from `~/.local/bin`.
  It is also a manual installation and does not require Node/npm.
- On Wayland, `wl-clipboard` provides the system clipboard. Ordinary yanks use
  it through the existing `clipboard=unnamed,unnamedplus` setting.
- The local plugin `~/projects/landmark.nvim` must be present.
- Lazy installs plugins; `:Lazy restore` restores revisions in `lazy-lock.json`.
  Tree-sitter installs the explicit parser list asynchronously on first launch.
  On a fresh machine, let installation finish before opening those filetypes;
  reopen any file opened before its parser was ready.
  `:TSUpdate` updates installed parsers to match the plugin; `:TSLog` shows errors.
  Telescope's native fzf extension and Markdown preview also have build hooks.
- Mason manages language-server installations as described above;
  runtimes and SimKit are installed separately.

Keep the terminal's own `TERM` value. `nv11.backup` is the historical wrapper,
preserved as a reference; it is not the current launcher.

## Upgrade changes and later review

- Tree-sitter now uses `main` and its current API. The explicit recovery `commit`
  pin has been removed; its reproducible revision remains in `lazy-lock.json`.
  Keep `lazy = false` and the `:TSUpdate` build hook.
- Highlighting and indentation follow the documented FileType callback pattern.
  Each configured parser uses its known filetypes, including aliases such as
  `sh` for Bash, React filetypes, JSONC, and the three custom Kotlin/SimKit types.
  Markdown and languages without indentation queries keep their fallback.
  The default install directory is used without an explicit `setup()` call.
- The inherited **100 KiB highlighting cutoff has been removed** to simplify
  the setup. Larger files now keep highlighting; revisit a limit if performance
  becomes a problem. The preserved 0.11 baseline retains its original cutoff.
- The same 25 parsers are configured. Terraform now also installs HCL as an
  upstream dependency, giving 26 installed parsers.
- Telescope 0.1.8 crashed in file previews because it used the removed Tree-sitter
  API. It is updated to 0.2.2, using `version = '*'` to follow stable releases
  instead of the old fixed tag. The exact revision remains in `lazy-lock.json`.
  Other plugin revisions are preserved.

Headless checks covered all parser queries, filetype detection, highlighting,
Markdown Lua injections, indentation, large-file behavior, and plugin startup.
The one-time verification scripts and reports are outside this repo under
`~/.local/state/nv10-restoration/upgrade-20260910/`. Basic interactive editing was
also reviewed before adopting this configuration.

Sources: [Neovim 0.12.5](https://github.com/neovim/neovim/releases/tag/v0.12.5),
[Tree-sitter setup](https://github.com/nvim-treesitter/nvim-treesitter/tree/main),
[Telescope 0.2.2](https://github.com/nvim-telescope/telescope.nvim/releases/tag/v0.2.2).

The workstation-wide recovery journal lives in Plutonic at
`~/projects/plutonic/computer-science/development-environment/bernard-recovery.md`.
The local, Git-ignored `RECOVERY.md` is a symlink to that journal; portable
Neovim setup instructions remain in this README.
