# Personal Ghostty themes

Six original palettes for Franz Gollhammer, designed around the existing Ubuntu
Sans Mono setup and long sessions with code, Git diffs, tmux, and agent output.
All three pairs use strongly saturated ANSI accents. Forge and Ember retain the
warmth of the existing Ubuntu themes, while Fjord explores a cooler alternative.
These are colour-only themes: font, spacing, opacity, shortcuts, and shell
behaviour remain in `config`.

![Forge, Fjord and Ember in dark and light variants](previews/fg-themes.svg)

The preview is an illustration generated from the theme files, not a Ghostty
screenshot. It shows normal and bold coloured text, selection, cursor, inverse
text, and all 16 ANSI swatches. Font rendering depends on the viewer; Ubuntu Sans
Mono is preferred, with system monospace fallbacks.

| Pair | Character | Dark theme | Light theme |
| --- | --- | --- | --- |
| **FG Forge** | Warm graphite and paper, vivid copper, lime and teal | `fg-forge-dark` | `fg-forge-light` |
| **FG Fjord** | Cool slate and mist, electric blue, emerald and violet | `fg-fjord-dark` | `fg-fjord-light` |
| **FG Ember** | Ubuntu-inspired aubergine and porcelain, orange, hot pink and acid green | `fg-ember-dark` | `fg-ember-light` |

## Choose a pair

The existing active theme is unchanged. With this checkout's `ghostty/` directory
linked by `scripts/dotfiles_setup --profile full`, replace the existing `theme`
line in `ghostty/config` with one of these alternatives:

```ini
theme = dark:fg-forge-dark,light:fg-forge-light
```

```ini
theme = dark:fg-fjord-dark,light:fg-fjord-light
```

```ini
theme = dark:fg-ember-dark,light:fg-ember-light
```

Ghostty follows the system appearance when both variants are specified. To pin
one variant, use its name alone, for example `theme = fg-fjord-light`. Reload
Ghostty with Command+Shift+Comma after editing the config.

To load a theme from an unlinked checkout, use its absolute path as the theme
value instead of its name. For example, replace the placeholder path below with
the actual worktree path:

```ini
theme = /absolute/path/to/dotfiles/ghostty/themes/fg-forge-dark
```

Theme search locations, absolute paths, and appearance switching are documented
in the [Ghostty theme guide](https://ghostty.org/docs/features/theme).

## Readability

Both modes preserve the usual ANSI colour roles. Light themes keep both colour
banks saturated and dark enough that `bold-color = bright` produces readable
text. Slot 8 is a readable secondary grey in every variant. Black and white slots
retain useful background colours for terminal applications.

Measured sRGB contrast ratios against each theme's default background:

| Theme | Default text | Lowest coloured ANSI / secondary grey | Selected text | Cursor text |
| --- | ---: | ---: | ---: | ---: |
| Forge Dark | 12.14:1 | 5.10:1 | 7.77:1 | 7.76:1 |
| Forge Light | 11.39:1 | 4.51:1 | 8.69:1 | 4.76:1 |
| Fjord Dark | 12.23:1 | 5.53:1 | 6.62:1 | 8.32:1 |
| Fjord Light | 10.35:1 | 4.56:1 | 8.97:1 | 4.78:1 |
| Ember Dark | 13.63:1 | 5.37:1 | 6.87:1 | 7.25:1 |
| Ember Light | 11.33:1 | 4.59:1 | 8.34:1 | 4.89:1 |

The ANSI measurement covers slots 1–6 and 8–14. Background-oriented slots 0, 7,
and 15 are excluded; their raw colours are intentionally not all readable as
text on the default background. Each theme sets `minimum-contrast = 4.5` so
Ghostty can adjust low-contrast text while retaining palette fills. This can
change the rendered colour; see the
[configuration reference](https://ghostty.org/docs/config/reference#minimum-contrast).

These measurements describe the supplied colour pairs, not every application
state. Applications can set their own true colours, backgrounds, dim text, or
selection styles. The themes leave palette slots 16–255 at Ghostty's defaults.
