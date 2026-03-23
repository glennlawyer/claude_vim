#!/bin/bash
# Stop hook: copies the last assistant response to the clipboard via pbcopy

payload=$(cat)
transcript_path=$(echo "$payload" | jq -r '.transcript_path // empty')

if [ -z "$transcript_path" ]; then
    exit 0
fi

text=$(tail -r "$transcript_path" | jq -r 'select(.message.role == "assistant") | [.message.content[] | select(.type == "text") | .text] | join("") | select(length > 0)' | head -n 1)

if [ -n "$text" ]; then
    echo -n "$text" | pbcopy
fi
