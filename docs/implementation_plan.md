# Claude Vim — High-Level Implementation Plan

## Context

The goal is a tight Vim + Claude Code workflow inside tmux. The user composes prompts in Vim, sends them to a Claude pane, and switches fluidly between the two. Rather than a generic plugin, this is built around a dedicated `.cld` filetype — a first-class "Claude buffer" — so all behavior is opt-in and scoped. Everything is Vimscript for Vim (classic) compatibility.

---

## Architecture

### Components

```
claude_vim/
├── vim/                          # Vim plugin (added to runtimepath)
│   ├── ftdetect/
│   │   └── cld.vim               # Auto-detect *.cld files
│   ├── ftplugin/
│   │   └── cld.vim               # Keybindings & buffer config for .cld files
│   ├── syntax/
│   │   └── cld.vim               # Syntax highlighting for .cld buffers
│   └── plugin/
│       └── claude.vim            # Core functions: tmux pane detection, send text
├── scripts/
│   └── claude-layout.sh          # Shell script: create/attach tmux layout
├── docs/
│   └── implementation_plan.md    # This file
└── install.sh                    # Adds vim/ to runtimepath in user's .vimrc
```

### Key Architectural Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Vim integration method | Filetype plugin (not global) | Scoped, opt-in; no pollution of other buffers |
| Filetype | `.cld` | Custom, unambiguous; enables dedicated behavior |
| tmux communication | `tmux send-keys` + pane targeting | Native tmux; no daemons or named pipes needed |
| Pane discovery | Target by window name or pane title | User names their Claude pane; plugin finds it |
| Language | Vimscript only | Classic Vim compatibility |
| Installation | `install.sh` appends `set runtimepath` to `.vimrc` | Simple, auditable, reversible |

---

## Work Items

### WI-01 · ADR: Plugin Architecture
Write an ADR documenting the filetype plugin approach, tmux pane targeting strategy, and decision not to use a daemon.

### WI-02 · tmux Layout Script (`scripts/claude-layout.sh`)
Shell script that:
- Creates (or attaches to) a named tmux session
- Opens two panes:  Claude Code on the left, Vim on the right
- Names the Claude pane for reliable targeting by the Vim plugin

### WI-03 · Core Vim Plugin (`vim/plugin/claude.vim`)
Global Vimscript functions (available in any buffer):
- `ClaudeFindPane()` — locate the tmux pane running Claude
- `ClaudeSendText(text)` — send a string to that pane via `tmux send-keys`
- `ClaudeFocusPane()` / `ClaudeReturnPane()` — switch tmux focus

### WI-04 · Filetype Detection (`vim/ftdetect/cld.vim`)
One-liner: `autocmd BufRead,BufNewFile *.cld setfiletype cld`

### WI-05 · Filetype Plugin (`vim/ftplugin/cld.vim`)
Keybindings loaded only for `.cld` buffers:
- Send visual selection to Claude pane
- Send entire buffer to Claude pane
- Focus Claude pane / return to Vim
- Soft-wrap and sensible text editing defaults

### WI-06 · Syntax Highlighting (`vim/syntax/cld.vim`)
Lightweight highlighting for `.cld` files:
- Markdown-like headings and separators
- A `---` or `>>>` delimiter to visually separate prompt sections
- Optional: highlight fenced code blocks

### WI-07 · Installation Script (`install.sh`)
- Detects `.vimrc` location
- Appends `set runtimepath+=path/to/claude_vim/vim`
- Idempotent (checks before appending)
- Prints confirmation and next steps

### WI-08 · Documentation & README
- Update `README.md` with setup instructions and workflow demo
- Add usage notes: how to open a `.cld` file, what each keybinding does, how to configure the Claude pane name

---

## Implementation Order

```
WI-01 (ADR) → WI-02 (tmux layout) → WI-03 (core plugin)
            → WI-04 (ftdetect) → WI-05 (ftplugin) → WI-06 (syntax)
            → WI-07 (install) → WI-08 (docs)
```

WI-03 through WI-06 can largely be done in parallel once WI-02 is settled.

---

## Verification

All verification steps to be run by a human.
1. Run `install.sh` → confirm runtimepath entry added to `.vimrc`
2. Run `scripts/claude-layout.sh` → two-pane tmux session opens with Claude in one pane
3. Open `test.cld` in Vim → filetype detects as `cld`, syntax highlights
4. Select text in visual mode → trigger send keybinding → text appears in Claude pane
5. Trigger send-buffer keybinding → full buffer appears in Claude pane
6. Trigger focus keybinding → cursor moves to Claude pane; return keybinding brings it back
