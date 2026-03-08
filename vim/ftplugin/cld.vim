" vim/ftplugin/cld.vim
" Buffer-local settings and keybindings for .cld (Claude prompt) files.

if exists('b:did_ftplugin')
  finish
endif
let b:did_ftplugin = 1

" ── Open Claude pane if not already present ─────────────────────────────────
call ClaudeEnsurePane()

" ── Text editing defaults ────────────────────────────────────────────────────
setlocal wrap
setlocal linebreak
setlocal textwidth=0
setlocal noexpandtab
setlocal spelllang=en_us

" ── Keybindings ──────────────────────────────────────────────────────────────
" <Leader>cs  — Send visual selection to Claude pane
" <Leader>cb  — Send entire buffer to Claude pane
" <Leader>cf  — Focus Claude pane
" <Leader>cr  — Return to Vim pane
" <Leader>cy  — Insert tmux copy-buffer at cursor (after selecting in tmux copy mode)
" <Leader>cc  — Open Claude pane contents in a scratch buffer

" Send visual selection
xnoremap <buffer> <Leader>cs :<C-u>call <SID>SendSelection()<CR>

" Send entire buffer
nnoremap <buffer> <Leader>cb :call ClaudeSendText(join(getline(1, '$'), "\n"))<CR>

" Focus / return
nnoremap <buffer> <Leader>cf :call ClaudeFocusPane()<CR>
nnoremap <buffer> <Leader>cr :call ClaudeReturnPane()<CR>

" Pull from Claude
nnoremap <buffer> <Leader>cy :call ClaudeYankFromPane()<CR>
nnoremap <buffer> <Leader>cc :call ClaudeCapturePane()<CR>

" ── Helper: capture visual selection and send ────────────────────────────────
function! s:SendSelection() abort
  let [l:lstart, l:cstart] = getpos("'<")[1:2]
  let [l:lend,   l:cend]   = getpos("'>")[1:2]
  let l:lines = getline(l:lstart, l:lend)
  if len(l:lines) == 0
    return
  endif
  " Trim to exact column selection on first and last line
  let l:lines[-1] = l:lines[-1][:l:cend - 1]
  let l:lines[0]  = l:lines[0][l:cstart - 1:]
  call ClaudeSendText(join(l:lines, "\n"))
endfunction
