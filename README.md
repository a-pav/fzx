# fzx – fzf text expander

**fzx** is an all‑around dynamic text expander. First, thanks to **`fzf`** at its heart, it fuzzy‑matches against your drop‑ins. Also, instead of static snippets, **fzx drop‑ins are live shell scripts**. This means your expansions can be as simple as a static email signature, or as complex as fetching live data from an API and formatting the response. Furthermore, you can even pass additional arguments to your drop-ins on the fly.

Optionally, each drop‑in can also run a **"step‑in"** action right after expansion – for example, moving the cursor inside a code block you just pasted.

It intelligently adapts to where you're typing:

- In **GUI apps** (browsers, editors, etc.) → it expands the *last word you typed* on the fly, with zero interruption.
- In **terminal emulators** → it pops up an input prompt, then pastes the expanded text.

---
## Demo
<details>
	<summary><strong>Click</strong></summary>

<img width="480" height="340" alt="demo" src="https://github.com/user-attachments/assets/69ab563e-4eed-4229-afb0-337968591d5f" />
</details>

## Features

- **Fuzzy‑match** any drop‑in by filename – no more memorising exact names; just describe what you need.
- **Dynamic expansions** – drop‑ins are shell scripts with a `text()` function that can run any command, read a cache, or call an API.
- **Additional arguments** – `text()` function receives whatever you type after `_` as `$1`.
- **Step‑in actions** – define an optional `step_in()` function to move the cursor, press keys, or run post‑paste logic.
- **Smart terminal detection** – works automatically in most terminals (based on `WM_CLASS`).

---

## Installation

Clone the repository to `~/.fzx` (the script expects this path by default):

```sh
git clone https://github.com/a-pav/fzx ~/.fzx
```

---

## Dependencies

| Tool | Purpose |
|------|---------|
| [`fzf`](https://github.com/junegunn/fzf) | Fuzzy matching engine |
| `zenity` (Default) | Graphical input dialog |
| `xdotool` | Simulating key presses |
| `xclip` | Clipboard / primary selection utility |
| `xprop` (Optional) | For window class detection – only needed if your `xdotool` is older than 4.20 |
| `i3-input` (Optional) | Alternative input dialog for i3 users |

---

## Usage

### 1. Hybrid‑mode

Bind a key to `~/.fzx/bin/fzx` (no arguments).

**Keybinding example** (i3wm):

```sh
# Super+E triggers auto‑mode
bindsym $super+e exec ~/.fzx/bin/fzx
```

- In a **GUI app**, type a word, ***then*** hit your key – that last word is used as the query, and the expansion replaces it immediately.
- In a **terminal**, you hit the key ***first*** – an input dialog pops up, you type your query, hit Enter, and the expanded text is pasted.

---

### 2. Prompt-mode

Bind another key to `~/.fzx/bin/fzx --input`. This **always** opens the input dialog, no matter where you are. Terminal **auto-detection** is still at work, but you can also **enforce** a **terminal paste** on-demand.

**Keybinding example** (i3wm):

```sh
# Super+Alt+E forces the input prompt
bindsym $super+alt+e exec ~/.fzx/bin/fzx --input
```

- Type your query normally into the input dialog and let **auto-detection** decide how to paste the expanded text.
- To **enforce** a **terminal paste**, prefix your query with `~` (e.g., `~mygitemail`)
  - This is ideal for emulators such as VS Code's integrated terminal, where *you know* a terminal paste is required, but the auto-detection can't provide that.
- To **always enforce** a **terminal paste**, without prefixing your query with `~`, use `--tty` as the second argument in your keybind. (i.e. `--input --tty`)
  - This is ideal for users who opt for the **hybrid-mode** as their daily driver, but still want the ability to enforce a terminal paste when the need comes up.

**Pro tip:** Set both keybinds. Use hybrid-mode as the daily driver and prompt-mode for the tricky emulators.

---

## Writing Drop‑ins

Drop‑ins live in `~/.fzx/.drop-ins/`. Each file is a **shell script** that must define at least a `text()` function. The filename (without the `.sh` extension) is what `fzf` matches against. **Be as descriptive as you like in the filename** – it's a set-and-forget deal. Name it once, **`fzf`** finds it later.

### Minimal example – static text

`~/.fzx/.drop-ins/email_address.sh`:

```sh
text() {
  echo "email@example.com"
}
```

`~/.fzx/.drop-ins/email_signature.sh`:

```sh
text() {
  cat << EOF
Best regards,
John Doe
EOF
}
```

### Dynamic example – current timestamp

`~/.fzx/.drop-ins/now.sh`:

```sh
text() {
  date +%Y-%m-%d_%H-%M-%S
}
```

### Dynamic example – random password

`~/.fzx/.drop-ins/generate_random_password_string.sh`:

```sh
text() {
  local length="${1:-24}" # default: 24
  tr -dc 'A-Za-z0-9!@#$%^&*()_+-=' < /dev/urandom | head -c "$length"
}
```

> **Note:** `text()` receives everything after the first `_` in your query as `$1`. For example, `grandpw_32` passes `32` as `$1` to `generate_random_password_string.sh`.

### With a `step_in` action – code block cursor placement

`~/.fzx/.drop-ins/```_code_block.sh`:

```sh
text() {
  cat << EOF
\`\`\`$1

\`\`\`
EOF
}

step_in() {
  sleep 0.1
  xdotool key -c Up
}
```

> **Note:** `step_in()` runs immediately after the paste. Do the necessary `sleep` as required.

### The shell drop-in template

You can expand this template by `fzx` keyword which matches the filename of [this drop-in](.drop-ins/fzx_fzf_text_expander_shell_drop_in_template.sh).

```sh
# Shell drop-in for fzx

# Write your multiline string inside the cat, starting from column one.
# Otherwise, use echo or the command you want to get the text from.
text() {
  cat << EOF
^Start here... Substitutions like "$(echo $USER)" are also possible
EOF
}

# Write your xdotool command inside this function to step into the text after
# paste is done. Remember, step_in is called immediately after the text is pasted,
# so do the necessary sleep if needed.
step_in() {
  :
}
```

Have a look inside the [.drop-ins](.drop-ins/) directory for more examples.
Some are included purely because of their filename, while others contain useful representations.

---

## Configuration

You can tweak the `fzx` script directly – it's a single file with clear variables at the top, designed to be hackable:

- `FZF_BIN` – path to `fzf` if it's not in your `PATH` (default: `fzf`).
- `DROP_INS` – change the drop‑ins directory (default: `~/.fzx/.drop-ins`).
- `CHAR` – The character for enforcing terminal paste in `--input` mode (default: `~`).
- Terminal detection – edit [`bin/terminals.txt`](bin/terminals.txt) to add/remove `WM_CLASS` strings.
- Input method – swap `zenity_input` for `i3_input` if you prefer.

---

## Troubleshooting

| Issue | Likely fix |
|-------|------------|
| **fzf matching is off** | Open a terminal, `cd` to your drop‑ins directory and run `find * \| sed 's/\.sh$//' \| fzf`, then experiment with the matching and different filenames. |
| **xdotool key events are off** | Increase `sleep` values in `step_in()` or the main script – xdotool has its quirks. |
| **Auto‑detection doesn't work** | Add your terminal's `WM_CLASS` to the [`bin/terminals.txt`](bin/terminals.txt) file (or adjust the `grep` pattern in `is_terminal()` function). |
| **Paste doesn't work in terminal** | Adjust the `paste_terminal()` function. By default, it pastes with `Ctrl+Shift+V`. |
