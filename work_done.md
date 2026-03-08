
All done. Here's what was created:

  vim/
    ftdetect/cld.vim      ✓  sets filetype=cld for *.cld files
    ftplugin/cld.vim      ✓  keybindings + buffer defaults
    syntax/cld.vim        ✓  headings, delimiters, code blocks, bold/italic
    plugin/claude.vim     ✓  ClaudeFindPane / ClaudeSendText / ClaudeFocusPane /
   ClaudeReturnPane

  scripts/
    claude-layout.sh      ✓  tmux session: Claude left, Vim right

  docs/
    implementation_plan.md           ✓  (already written)
    architecture/adrs/
      adr-001-plugin-architecture.md ✓

  install.sh              ✓  idempotent runtimepath appender
  README.md               ✓  setup, keybindings, config reference

  To get going:

  bash install.sh
  chmod +x scripts/claude-layout.sh
  bash scripts/claude-layout.sh

  Then open any .cld file in the Vim pane and the plugin will be active.

