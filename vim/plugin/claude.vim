" vim/plugin/claude.vim
" Core functions for sending text from Vim to a Claude tmux pane.
" These are global and available in any buffer.

if exists('g:loaded_claude_vim')
  finish
endif
let g:loaded_claude_vim = 1

" Name of the tmux pane to target. Override in .vimrc:
"   let g:claude_pane_name = 'my-claude-pane'
if !exists('g:claude_pane_name')
  let g:claude_pane_name = 'claude'
endif

" ClaudeFindPane()
" Returns the tmux pane ID for the Claude pane.
" Prefers the stored ID set by ClaudeEnsurePane(); falls back to title search.
" Returns empty string if not found or not inside tmux.
function! ClaudeFindPane() abort
  if empty($TMUX)
    return ''
  endif
  " Use stored pane ID if available and still alive
  if exists('g:claude_pane_id') && !empty(g:claude_pane_id)
    let l:alive = systemlist('tmux list-panes -a -F "#{pane_id}"')
    if index(l:alive, g:claude_pane_id) >= 0
      return g:claude_pane_id
    endif
    unlet g:claude_pane_id
  endif
  " Fallback: search by pane title
  let l:lines = systemlist('tmux list-panes -a -F "#{pane_id} #{pane_title}"')
  for l:line in l:lines
    let l:parts = split(l:line, ' ', 1)
    if len(l:parts) >= 2 && l:parts[1] ==# g:claude_pane_name
      return l:parts[0]
    endif
  endfor
  return ''
endfunction

" ClaudeSendText(text)
" Sends a string to the Claude pane via tmux send-keys.
" Each line is sent separately; a final Enter submits.
function! ClaudeSendText(text) abort
  let l:pane = ClaudeFindPane()
  if empty(l:pane)
    echohl WarningMsg
    echom 'claude-vim: Claude pane "' . g:claude_pane_name . '" not found.'
    echohl None
    return
  endif
  " Escape single quotes in the text for shell safety
  let l:safe = substitute(a:text, "'", "'\\\\''", 'g')
  call system("tmux send-keys -t " . shellescape(l:pane) . " " . shellescape(l:safe) . " Enter")
endfunction

" ClaudeFocusPane()
" Moves tmux focus to the Claude pane. Stores the current pane so
" ClaudeReturnPane() can come back.
function! ClaudeFocusPane() abort
  if empty($TMUX)
    echohl WarningMsg | echom 'claude-vim: not inside tmux.' | echohl None
    return
  endif
  let l:pane = ClaudeFindPane()
  if empty(l:pane)
    echohl WarningMsg
    echom 'claude-vim: Claude pane "' . g:claude_pane_name . '" not found.'
    echohl None
    return
  endif
  " Remember where we are
  let g:claude_return_pane = systemlist('tmux display-message -p "#{pane_id}"')[0]
  call system('tmux select-pane -t ' . shellescape(l:pane))
endfunction

" ClaudeReturnPane()
" Returns tmux focus to the pane that was active before ClaudeFocusPane().
function! ClaudeReturnPane() abort
  if !exists('g:claude_return_pane') || empty(g:claude_return_pane)
    return
  endif
  call system('tmux select-pane -t ' . shellescape(g:claude_return_pane))
endfunction

" ClaudeYankFromPane()
" Inserts the tmux paste buffer (populated via tmux copy mode) at the cursor.
" Workflow: in tmux copy mode, select text → Enter to copy → back in Vim, <Leader>cy.
function! ClaudeYankFromPane() abort
  if empty($TMUX)
    echohl WarningMsg | echom 'claude-vim: not inside tmux.' | echohl None
    return
  endif
  let l:text = system('tmux save-buffer -')
  if v:shell_error || empty(l:text)
    echohl WarningMsg | echom 'claude-vim: tmux paste buffer is empty.' | echohl None
    return
  endif
  " Remove trailing newline added by tmux save-buffer
  let l:text = substitute(l:text, '\n$', '', '')
  let l:lines = split(l:text, '\n', 1)
  call append(line('.'), l:lines)
endfunction

" ClaudeEnsurePane()
" Creates the Claude pane if it doesn't already exist in the current tmux window.
" Splits the current window horizontally, names the new pane 'claude', and starts claude.
function! ClaudeEnsurePane() abort
  if empty($TMUX)
    return
  endif
  if !empty(ClaudeFindPane())
    return
  endif
  " Split horizontally; -b puts new pane on left; -d keeps focus on vim; -P -F prints new pane's id
  let l:claude_pane = systemlist('tmux split-window -h -b -d -P -F "#{pane_id}"')[0]
  let g:claude_pane_id = l:claude_pane
  call system('tmux send-keys -t ' . shellescape(l:claude_pane) . ' "claude" Enter')
endfunction

" ClaudeCapturePane()
" Opens a scratch buffer containing the full visible content of the Claude pane.
function! ClaudeCapturePane() abort
  let l:pane = ClaudeFindPane()
  if empty(l:pane)
    echohl WarningMsg
    echom 'claude-vim: Claude pane "' . g:claude_pane_name . '" not found.'
    echohl None
    return
  endif
  let l:lines = systemlist('tmux capture-pane -t ' . shellescape(l:pane) . ' -p')
  " Open (or reuse) a scratch buffer named [Claude Output]
  let l:bufname = '[Claude Output]'
  let l:bufnr = bufnr(l:bufname)
  if l:bufnr == -1
    execute 'new ' . l:bufname
  else
    let l:winnr = bufwinnr(l:bufnr)
    if l:winnr == -1
      execute 'split +buffer' . l:bufnr
    else
      execute l:winnr . 'wincmd w'
    endif
  endif
  setlocal buftype=nofile bufhidden=wipe noswapfile
  " Replace buffer contents with captured output
  silent %delete _
  call setline(1, l:lines)
  normal! G
endfunction
