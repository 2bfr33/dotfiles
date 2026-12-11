# dotfiles

My Windows terminal setup: PowerShell 7 profile, oh-my-posh theme, modern CLI tools
(eza, bat, fd, ripgrep, fzf, dust, btop, delta, zoxide) and [topgrade](https://github.com/topgrade-rs/topgrade)
for updating everything with one command.

## Install on a new PC

Open PowerShell (as a normal user, not admin) and run:

```powershell
irm https://raw.githubusercontent.com/2bfr33/dotfiles/main/install.ps1 | iex
```

Running it again is safe: it skips what is already installed and backs up files it replaces (`*.bak`).

## Everyday use

```powershell
Update-DevTools            # pull these dotfiles, then update all tools via topgrade
Update-DevTools --dry-run  # only show what would be updated
```

## Change something

Edit files in `~/dotfiles`, then `git commit` and `git push`. The other PCs get the change on their next `Update-DevTools`.

| File | What it is |
| --- | --- |
| `powershell/profile.ps1` | aliases, prompt, `Update-DevTools` |
| `oh-my-posh/theme.omp.json` | prompt theme |
| `topgrade/topgrade.toml` | topgrade settings (extra commands, disabled steps) |
| `install.ps1` | installer |
