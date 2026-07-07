# keyswap

Swap the **`§`** and **`` ` ``** keys on a MacBook's built-in ISO keyboard — natively, persistently, and **without touching external keyboards**.

On Apple ISO keyboards the physical `§` key sits top-left (below <kbd>Esc</kbd>) and the backtick `` ` `` sits next to the left <kbd>Shift</kbd> — the reverse of what most people expect and of the PC ISO convention. `keyswap` puts the backtick back where your fingers look for it.

It uses only the OS: Apple's built-in `hidutil`. No drivers, no background daemons, no Karabiner-Elements.

## How it works

`hidutil` remaps keys at the **HID hardware layer**, before macOS translates a keypress into a character. Two HID usage codes get swapped:

| Physical key (Apple ISO)        | HID usage code | HID name                     |
| ------------------------------- | -------------- | ---------------------------- |
| `§` — top-left, below Esc       | `0x700000064`  | Keyboard Non-US \ and \|     |
| `` ` `` — next to left Shift    | `0x700000035`  | Keyboard Grave Accent and Tilde |

Because it works below the keyboard-layout translation, the swap is **layout-independent** — it behaves identically whether your input source is English, Bulgarian, or anything else.

The mapping is applied with `--match` to **`Apple Internal Keyboard / Trackpad` only**, so any external keyboard you plug in keeps its normal behaviour.

A small **LaunchAgent** re-applies the swap at every login (the mapping itself is not kept by macOS across reboots).

## Requirements

- A Mac with an ISO/international built-in keyboard
- macOS with `hidutil` (Sierra 10.12 and later). Tested on **macOS 26.5 "Tahoe"**.
- No admin rights needed — `hidutil` runs without `sudo` on macOS 15+.

## Install

```bash
git clone https://github.com/NPashofff/keyswap.git
cd keyswap
./install.sh
```

The installer copies the script to `~/.local/bin`, makes sure that folder is on your `PATH`, installs the login LaunchAgent, and enables the swap immediately.

**Test it:** the top-left key (below Esc) should now type `` ` `` (and `~` with Shift); the key next to left Shift should type `§` (and `±` with Shift).

> On macOS Sequoia/Tahoe the first run may need a one-time permission:
> **System Settings → Privacy & Security → Input Monitoring** → enable `/bin/bash`, then run `keyswap on`.

## Usage

Day to day you don't need to run anything — it's enabled automatically at login. When you do want manual control:

```bash
keyswap on       # enable the swap (built-in keyboard only)
keyswap off      # disable it, restore original keys
keyswap status   # show the current state
```

## Uninstall

```bash
./uninstall.sh
```

This restores the original key mapping, unloads and deletes the LaunchAgent, and removes the script. (The one-line `PATH` addition in `~/.zprofile` is left in place; remove it by hand if you like.)

## Notes & caveats

- **`keyswap off` clears *all* `hidutil` user key mappings.** A global `--set` is the only way to also drop a per-device mapping. If you use other `hidutil` remaps, edit the `off` branch in the script.
- **External PC-ISO keyboards** may report their top-left key as `0x700000035` instead of `0x700000064` (the opposite of Apple). This tool only maps the built-in keyboard, so it won't disturb them — but it's why a *global* swap would flip an external keyboard the wrong way.
- If macOS wrongly detects an **external** keyboard's physical type (ANSI vs ISO), that's a separate issue fixed via `/Library/Preferences/com.apple.keyboardtype.plist` or the Keyboard Setup Assistant, not by this tool.

## Why not Karabiner-Elements?

Karabiner works and is actively maintained, but for a single two-key swap it's heavy: a driver extension, background services, and Input Monitoring permissions. `keyswap` is ~30 lines of shell over a tool Apple already ships.

## Sources

- Apple Technical Note **TN2450** — *Remapping Keys in macOS* (the official `hidutil` / `UserKeyMapping` mechanism)
- Community write-ups documenting the ISO `§`/`` ` `` HID codes and the LaunchAgent persistence pattern (rogeriopvl, joshua.hu, konkit.tech, paultheman gist, 2020–2026)

## License

MIT — see [LICENSE](LICENSE).
