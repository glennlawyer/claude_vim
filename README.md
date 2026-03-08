# Claude Vim

A tight Vim + Claude Code workflow inside tmux. Compose prompts in Vim, send them to Claude, and switch between panes fluidly — all from the keyboard.

---

## How it works

- A shell script (`scripts/claude-layout.sh`) creates a tmux session with **Claude Code on the left** and **Vim on the right**.
- A custom `.cld` filetype turns any `.cld` file into a first-class "Claude buffer" with dedicated keybindings and syntax highlighting.
- Text is sent to Claude via `tmux send-keys` — no daemon, no background process.

---

## Requirements

- Vim (classic or 8+)
- tmux
- Claude Code CLI (`claude`)

---

## Installation

```bash
git clone <this-repo> ~/claude_vim
cd ~/claude_vim
bash install.sh
```

`install.sh` appends one line to your `.vimrc`:

```vim
set runtimepath+=~/claude_vim/vim
```

It is idempotent — safe to run more than once.

---

## Starting a session

```bash
bash scripts/claude-layout.sh
# or with a specific .cld file:
bash scripts/claude-layout.sh claude-vim prompt.cld
```

This creates (or reattaches to) a tmux session named `claude-vim` with:

| Pane  | Contents    |
|-------|-------------|
| Left  | Claude Code |
| Right | Vim         |

---

## Working with `.cld` files

Open or create any file ending in `.cld`:

```
vim my-prompt.cld
```

Vim detects the filetype automatically and loads the plugin.

### Keybindings (in `.cld` buffers)

| Key           | Mode   | Action                                                    |
|---------------|--------|-----------------------------------------------------------|
| `<Leader>cs`  | Visual | Send selected text to Claude                              |
| `<Leader>cb`  | Normal | Send entire buffer to Claude                              |
| `<Leader>cf`  | Normal | Focus the Claude pane                                     |
| `<Leader>cr`  | Normal | Return focus to Vim                                       |
| `<Leader>cy`  | Normal | Insert tmux copy buffer at cursor                         |
| `<Leader>cc`  | Normal | Open Claude pane contents in a scratch buffer             |

`<Leader>` defaults to `\`. Set your own with `let mapleader = ","` in `.vimrc`.

### Suggested workflow

**Sending prompts:**
1. Write your prompt in `prompt.cld`.
2. Select the section you want to send (visual mode) and press `<Leader>cs`, **or** press `<Leader>cb` to send the whole buffer.
3. Press `<Leader>cf` to jump to the Claude pane and read the response.
4. Press `<Leader>cr` to return to Vim and continue editing.

**Pulling Claude's output back into Vim:**

Option A — select exactly what you want:
1. In the tmux Claude pane, enter copy mode (`prefix` + `[`).
2. Select the text (code block, paragraph, etc.) and press `Enter` to copy.
3. Back in Vim, press `<Leader>cy` to insert it at the cursor.

Option B — capture the whole pane:
1. Press `<Leader>cc` to open a `[Claude Output]` scratch buffer with the full pane contents.
2. Yank whatever you need and paste it into your working buffer.

---

## Configuration

Add these to your `.vimrc` to override defaults:

```vim
" Name of the tmux pane to target (must match the pane title set by claude-layout.sh)
let g:claude_pane_name = 'claude'
```

To use a custom pane name, update both `.vimrc` and the `select-pane -T` call in `scripts/claude-layout.sh`.

---

## File structure

```
claude_vim/
├── vim/
│   ├── ftdetect/cld.vim      # Auto-detect *.cld files
│   ├── ftplugin/cld.vim      # Keybindings & buffer settings
│   ├── syntax/cld.vim        # Syntax highlighting
│   └── plugin/claude.vim     # Core tmux functions
├── scripts/
│   └── claude-layout.sh      # tmux session setup
├── docs/
│   ├── implementation_plan.md
│   └── architecture/adrs/
│       └── adr-001-plugin-architecture.md
└── install.sh
```

---

## Uninstall

Remove the two lines added by `install.sh` from your `.vimrc`:

```vim
" claude-vim
set runtimepath+=~/claude_vim/vim
```
