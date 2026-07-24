# Foursight

A two-line, bubble-style prompt theme, available for two shells:

- **[oh-my-posh](https://ohmyposh.dev/)** — [`posh/foursight.omp.json`](posh/foursight.omp.json) (PowerShell, zsh, bash, etc.)
- **[oh-my-zsh](https://ohmyz.sh/)** — [`zsh/foursight.zsh-theme`](zsh/foursight.zsh-theme) (zsh only)

The oh-my-zsh version was the original; the oh-my-posh version is a port of it (itself adapted
from `clean` and `bureau`). Both now share the same layout, git-status glyphs, and colors, pulled
from the [Carbonfox](https://github.com/EdenEast/nightfox.nvim) palette, based on IBM's Carbon /
oxocarbon design language.

## Layout

```
 user@host    ~/path/to/dir                                    [  main ✓ ]  [ 21:26:01 ]
>
```

- **Left, line 1:** username@hostname, a small gap, then the current directory.
- **Right, line 1:** git status, current time, right-aligned.
- **Line 2:** a plain `>` prompt character where you actually type. Plain ASCII on purpose, so it
  renders correctly even without a Nerd Font.

## Why two lines

The right-aligned time/git segments live on the same line as the path, but leave no room to type
next to them. Line 2 exists purely to give you a clean spot to type — in the zsh theme this is the
split between `PROMPT` (your typing line) and `RPROMPT` (git/status info above it); the oh-my-posh
port mirrors it with a second `newline: true` block.

### Segments

| Segment | Shows | Color |
|---|---|---|
| Session | `user@host` | Carbon green `#25be6a` on `#161616` |
| Path | current directory | Carbon blue `#78a9ff` on `#161616` |
| Time | `HH:MM:SS`, 24-hour | Carbon fg-white `#dfdfe0` on `#282828` |
| Git | branch + status | Carbon fg-white `#dfdfe0` on `#282828` |
| Prompt char | `> ` | Carbon pink `#ee5396` |

### Git status glyphs

| Glyph | Meaning | Color |
|---|---|---|
| `●` | staged changes present | Carbon green `#25be6a` |
| `●` | unstaged/working changes present | Carbon pink `#ee5396` (Carbonfox has no true yellow) |
| `▴` | ahead of upstream | Carbon cyan `#33b1ff` |
| `▾` | behind upstream | Carbon purple `#be95ff` |
| `(*)` | stash present | Carbon teal `#08bdba` |
| `✓` | clean — no staged or unstaged changes | Carbon green `#25be6a` |

One difference between the ports: oh-my-posh's git segment doesn't expose untracked files as a
signal distinct from other working-tree changes, so untracked files fold into the same pink
"working changed" dot rather than getting their own color. The zsh theme's `git status --porcelain`
parsing can tell them apart, but now uses the same unstaged-pink color for both rather than a
separate one, to keep the two ports visually identical.

______________________________________________________________________

## oh-my-posh setup

**Requires:** a [Nerd Font](https://www.nerdfonts.com/), for the bubble end-caps (`/`,
Unicode `/`). Without one, these render as boxes or `?`. The prompt character itself
(`>`) does not need a Nerd Font. Also requires oh-my-posh installed and initialized in your shell
profile.

**1. Save the config file** to the standard oh-my-posh themes location for your OS:

| OS | Destination |
|---|---|
| Windows (PowerShell) | `$env:USERPROFILE\.config\oh-my-posh\foursight.omp.json` (same as `~\.config\oh-my-posh\`) |
| macOS | `~/.config/oh-my-posh/foursight.omp.json` |
| Linux | `~/.config/oh-my-posh/foursight.omp.json` |

**2. Point your shell's init at it:**

PowerShell (`$PROFILE`):

```powershell
oh-my-posh init pwsh --config ~/.config/oh-my-posh/foursight.omp.json | Invoke-Expression
```

Zsh (`.zshrc`):

```zsh
eval "$(oh-my-posh init zsh --config ~/.config/oh-my-posh/foursight.omp.json)"
```

Bash (`.bashrc`):

```bash
eval "$(oh-my-posh init bash --config ~/.config/oh-my-posh/foursight.omp.json)"
```

Check `$env:POSH_THEME` (PowerShell) or your profile file directly if you're ever unsure which
theme file is actually loaded — edits only take effect on the file oh-my-posh is pointed at.

### Suppressing the PowerShell startup banner

Not part of the theme itself, but related: PowerShell's version/copyright banner prints before
your profile (and therefore oh-my-posh) ever loads, so it can't be silenced from the profile. Add
`-NoLogo` to the launch command instead — e.g. in Windows Terminal's profile `commandline`:

```
powershell.exe -NoLogo
```

### Customizing

- **Colors:** every color is a plain hex string in the JSON — swap any `background`/`foreground`
  value directly.
- **Gap between bubbles:** controlled by the empty `text` segment between `session` and `path`;
  change `"template": "  "` to adjust the width.
- **Prompt character:** the last block's `template` (`"> "`) — swap for any character or Nerd Font
  glyph you prefer.

______________________________________________________________________

## oh-my-zsh setup

**Requires:** [oh-my-zsh](https://ohmyz.sh/) installed, a `zsh` shell, and a **true-color
terminal** (the theme uses `%F{#hexcolor}` escapes to match the oh-my-posh palette exactly — most
modern terminals support this, but very old/limited ones may not render the hex colors correctly).
On Windows this means running under WSL or another POSIX environment — plain Windows/PowerShell
can't run zsh, so use the oh-my-posh version above there instead.

**1. Save the theme file** to oh-my-zsh's custom themes directory:

| OS | Destination |
|---|---|
| Windows (via WSL) | `~/.oh-my-zsh/custom/themes/foursight.zsh-theme` (inside the WSL filesystem) |
| macOS | `~/.oh-my-zsh/custom/themes/foursight.zsh-theme` |
| Linux | `~/.oh-my-zsh/custom/themes/foursight.zsh-theme` |

If you've set a custom `$ZSH_CUSTOM`, use `$ZSH_CUSTOM/themes/foursight.zsh-theme` instead.

**2. Set the theme in `.zshrc`:**

```zsh
ZSH_THEME="foursight"
```

Then restart your shell (or `source ~/.zshrc`).

### Customizing

- **Colors:** every color is a `%F{#hexcolor}` escape (`%f` resets) — swap any hex value directly;
  they're the same Carbonfox hex codes as the JSON theme, so the two stay easy to keep in sync.
- **User symbol:** `generate_emoticon()` picks a random eye/mouth pair from the `eyes`/`mouths`
  arrays on every prompt — edit those arrays to change the pool, or replace the function body with
  a static string if you'd rather not have it randomize.
- **Right-prompt spacing:** `get_space()` pads between the left and right segments to fill the
  terminal width; it accounts for zsh prompt escapes so it shouldn't normally need touching.
