#!/usr/bin/env bash
# claude-layout.sh
# Creates (or attaches to) a tmux session with Claude Code on the left, Vim on the right.
# Usage: ./scripts/claude-layout.sh [session-name] [file.cld]

SESSION="${1:-claude-vim}"
CLD_FILE="${2:-}"

# If already inside the target session, do nothing
if [ -n "$TMUX" ] && [ "$(tmux display-message -p '#S')" = "$SESSION" ]; then
  echo "Already inside session '$SESSION'."
  exit 0
fi

# Attach to existing session if it exists
if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "Attaching to existing session '$SESSION'..."
  tmux attach-session -t "$SESSION"
  exit 0
fi

# Create new session with the Claude pane (left / pane 0)
tmux new-session -d -s "$SESSION" -x "$(tput cols)" -y "$(tput lines)"

# Name the first pane 'claude' and start Claude Code
tmux select-pane -t "$SESSION:0.0" -T "claude"
tmux send-keys -t "$SESSION:0.0" "claude" Enter

# Split right — this becomes the Vim pane
tmux split-window -t "$SESSION:0.0" -h

# Name the right pane 'vim'
tmux select-pane -t "$SESSION:0.1" -T "vim"

# Open Vim in the right pane, with the .cld file if provided
if [ -n "$CLD_FILE" ]; then
  today=$(date +%Y-%m-%d)
  CLD_FILE="prompts_$(today).cld"
fi
echo $CLD_FILE

tmux send-keys -t "$SESSION:0.1" "printf '\\033]2;\\007' && vim -c 'set notitle' $CLD_FILE" Enter

# Focus the Vim pane on attach
tmux select-pane -t "$SESSION:0.1"

echo "Session '$SESSION' created."
echo "  Left pane : claude"
echo "  Right pane:    vim"
echo ""
echo "Attaching..."
tmux attach-session -t "$SESSION"
