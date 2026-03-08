" vim/syntax/cld.vim
" Syntax highlighting for .cld (Claude prompt) files.

if exists('b:current_syntax')
  finish
endif

" ── Headings (# / ## / ###) ──────────────────────────────────────────────────
syntax match cldHeading1 /^#\s.\+$/
syntax match cldHeading2 /^##\s.\+$/
syntax match cldHeading3 /^###\s.\+$/

" ── Section delimiters ───────────────────────────────────────────────────────
syntax match cldDelimiter /^---\+$/
syntax match cldDelimiter /^>>>\+$/

" ── Fenced code blocks  (``` ... ```) ────────────────────────────────────────
syntax region cldCode start=/^```/ end=/^```/ keepend

" ── Inline code (`...`) ──────────────────────────────────────────────────────
syntax region cldInlineCode start=/`/ end=/`/ oneline

" ── Bold (**...**) ───────────────────────────────────────────────────────────
syntax region cldBold start=/\*\*/ end=/\*\*/ oneline

" ── Italics (*...*) ──────────────────────────────────────────────────────────
syntax region cldItalic start=/\*[^*]/ end=/[^*]\*/ oneline

" ── Highlight links ──────────────────────────────────────────────────────────
highlight default link cldHeading1   Title
highlight default link cldHeading2   Statement
highlight default link cldHeading3   Identifier
highlight default link cldDelimiter  Special
highlight default link cldCode       Comment
highlight default link cldInlineCode Constant
highlight default link cldBold       Bold
highlight default link cldItalic     Italic

let b:current_syntax = 'cld'
