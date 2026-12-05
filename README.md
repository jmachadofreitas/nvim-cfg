# nvim-cfg

Personal Neovim config, derived from Kickstart.

Modules are under `lua/config/` and `lua/optional/`

## Summary

- Requires Neovim 0.12 or newer (uses the built-in `vim.pack`)
- Main targets: WSL, Linux, macOS
- Native Windows is not a target for this setup
- Main entrypoint: [init.lua](./init.lua)
- Daily reminders inside Neovim: `:help nvim-cfg`

## Install

Clone to the standard config path:

```sh
git clone https://github.com/jmachadofreitas/nvim-cfg.git "${XDG_CONFIG_HOME:-$HOME/.config}"/nvim
```

## Dependencies

Usually needed:

- `git`
- `make`
- `unzip`
- a C compiler such as `gcc` or `clang`
- `ripgrep`
- `fd` or `fd-find`
- a clipboard provider such as `xclip`, `xsel`, `pbcopy`, or `wl-clipboard`

Optional:

- a Nerd Font if `vim.g.have_nerd_font = true`
- language runtimes/toolchains as needed

Notes:

- `telescope-fzf-native.nvim` only builds when `make` is available
- Treesitter parsers are installed from inside Neovim
- Mason manages LSP tools inside Neovim's data directory

## System References

I do not keep per-OS install recipes here.

- Kickstart README:
  https://github.com/nvim-lua/kickstart.nvim
- Neovim install instructions:
  https://github.com/neovim/neovim/blob/master/INSTALL.md

## Maintenance

Inside Neovim:

- inspect plugin state:
  `:ConfigStatus`
- update plugins:
  `:ConfigUpdate`
- check providers and environment:
  `:checkhealth`
  Config-specific checks live in `lua/nvim_cfg/health.lua` and are available
  through `:checkhealth nvim_cfg`. They check the "Usually needed" executables
  listed above, except the clipboard provider, which `:checkhealth` covers.

## Local Help

Run `:helptags` after cloning this config, or after editing files under `doc/`.
It generates the help tag index that makes `:help nvim-cfg` and `:help cfg`
work inside Neovim. `:help nvim-cfg` is the index page for the local docs.
Generate helptags once:

```vim
:helptags ~/.config/nvim/doc
```
