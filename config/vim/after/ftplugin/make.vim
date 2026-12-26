" ==============================================================================
" Native Autocomplete for Makefiles (vsnip snippets + GNU Make + buffer symbols)
" ==============================================================================
setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0

let s:make_keywords = [
  \ {'word': '.PHONY:',         'menu': '[make]', 'info': 'Declare phony targets'},
  \ {'word': '.DEFAULT_GOAL :=', 'menu': '[make]', 'info': 'Default target to build'},
  \ {'word': '.SILENT:',        'menu': '[make]', 'info': 'Suppress command echo'},
  \ {'word': '.SUFFIXES:',      'menu': '[make]', 'info': 'Clear or set suffix rules'},
  \ {'word': '.DELETE_ON_ERROR:', 'menu': '[make]', 'info': 'Delete target if recipe fails'},
  \ {'word': 'include ',        'menu': '[make]', 'info': 'Include another Makefile'},
  \ {'word': '-include ',       'menu': '[make]', 'info': 'Include Makefile (ignore if missing)'},
  \ {'word': 'ifeq (',          'menu': '[make]', 'info': 'Conditional equality check'},
  \ {'word': 'ifneq (',         'menu': '[make]', 'info': 'Conditional inequality check'},
  \ {'word': 'ifdef ',          'menu': '[make]', 'info': 'Conditional if variable defined'},
  \ {'word': 'ifndef ',         'menu': '[make]', 'info': 'Conditional if variable undefined'},
  \ {'word': 'else',            'menu': '[make]', 'info': 'Conditional else branch'},
  \ {'word': 'endif',           'menu': '[make]', 'info': 'End conditional block'},
  \ {'word': 'export ',         'menu': '[make]', 'info': 'Export variable to sub-processes'},
  \ {'word': 'override ',       'menu': '[make]', 'info': 'Override command-line variable'},
  \ {'word': 'wildcard',        'menu': '[func]', 'info': '$(wildcard pattern) — list matching files'},
  \ {'word': 'patsubst',        'menu': '[func]', 'info': '$(patsubst pattern,replacement,text)'},
  \ {'word': 'subst',           'menu': '[func]', 'info': '$(subst from,to,text)'},
  \ {'word': 'shell',           'menu': '[func]', 'info': '$(shell command) — execute shell command'},
  \ {'word': 'addprefix',       'menu': '[func]', 'info': '$(addprefix prefix,names...)'},
  \ {'word': 'addsuffix',       'menu': '[func]', 'info': '$(addsuffix suffix,names...)'},
  \ {'word': 'filter',          'menu': '[func]', 'info': '$(filter pattern...,text)'},
  \ {'word': 'filter-out',      'menu': '[func]', 'info': '$(filter-out pattern...,text)'},
  \ {'word': 'foreach',         'menu': '[func]', 'info': '$(foreach var,list,text)'},
  \ {'word': 'notdir',          'menu': '[func]', 'info': '$(notdir names...) — filename without dir'},
  \ {'word': 'dir',             'menu': '[func]', 'info': '$(dir names...) — directory part'},
  \ {'word': 'basename',        'menu': '[func]', 'info': '$(basename names...) — strip extension'},
  \ {'word': 'abspath',         'menu': '[func]', 'info': '$(abspath names...)'},
  \ {'word': 'realpath',        'menu': '[func]', 'info': '$(realpath names...)'},
  \ {'word': 'info',            'menu': '[func]', 'info': '$(info text) — print message'},
  \ {'word': 'warning',         'menu': '[func]', 'info': '$(warning text) — print warning'},
  \ {'word': 'error',           'menu': '[func]', 'info': '$(error text) — abort with error'},
  \ {'word': 'CC',              'menu': '[var]',  'info': 'C compiler (gcc / clang)'},
  \ {'word': 'CXX',             'menu': '[var]',  'info': 'C++ compiler (g++ / clang++)'},
  \ {'word': 'CFLAGS',          'menu': '[var]',  'info': 'C compiler flags'},
  \ {'word': 'CXXFLAGS',        'menu': '[var]',  'info': 'C++ compiler flags'},
  \ {'word': 'CPPFLAGS',        'menu': '[var]',  'info': 'Preprocessor flags (-I, -D)'},
  \ {'word': 'LDFLAGS',         'menu': '[var]',  'info': 'Linker flags (-L, -l)'},
  \ {'word': 'LDLIBS',          'menu': '[var]',  'info': 'Libraries to link'},
  \ {'word': 'TARGET',          'menu': '[var]',  'info': 'Output binary name'},
  \ {'word': 'SRCS',            'menu': '[var]',  'info': 'Source files list'},
  \ {'word': 'OBJS',            'menu': '[var]',  'info': 'Object files list'},
  \ {'word': 'DEPS',            'menu': '[var]',  'info': 'Dependency (.d) files list'},
  \ {'word': 'BUILD_DIR',       'menu': '[var]',  'info': 'Build output directory'},
  \ {'word': 'SRC_DIR',         'menu': '[var]',  'info': 'Source directory'},
  \ {'word': 'INC_DIR',         'menu': '[var]',  'info': 'Header include directory'},
  \ {'word': 'MOC',             'menu': '[var]',  'info': 'Qt Meta-Object Compiler (/usr/lib/qt6/moc)'},
  \ ]

function! MakefileComplete(findstart, base) abort
  if a:findstart
    let l:line = getline('.')
    let l:start = col('.') - 1
    while l:start > 0 && l:line[l:start - 1] =~# '[A-Za-z0-9_.-]'
      let l:start -= 1
    endwhile
    return l:start
  endif

  let l:items = []
  let l:seen = {}
  let l:base_l = tolower(a:base)

  " 1. vsnip snippets for Makefile (highest priority!)
  if exists('*vsnip#get_complete_items')
    for l:s in vsnip#get_complete_items(bufnr('%'))
      if empty(l:base_l) || stridx(tolower(l:s.word), l:base_l) == 0 || stridx(tolower(l:s.word), l:base_l) > 0
        if !has_key(l:seen, l:s.word)
          let l:seen[l:s.word] = 1
          call add(l:items, {
            \ 'word': l:s.word,
            \ 'abbr': l:s.word,
            \ 'menu': '[snip] ' . get(l:s, 'menu', ''),
            \ 'kind': 'S',
            \ })
        endif
      endif
    endfor
  endif

  " 2. Variables & targets already defined in this Makefile
  for l:ln in getline(1, '$')
    let l:mvar = matchlist(l:ln, '^\s*\([A-Za-z_][A-Za-z0-9_]*\)\s*[:+?]\?=')
    if !empty(l:mvar) && !has_key(l:seen, l:mvar[1])
      if empty(l:base_l) || stridx(tolower(l:mvar[1]), l:base_l) >= 0
        let l:seen[l:mvar[1]] = 1
        call add(l:items, {'word': l:mvar[1], 'menu': '[local var]', 'kind': 'v'})
      endif
    endif
    let l:mtgt = matchlist(l:ln, '^\([A-Za-z0-9_.-]\+\)\s*:[^=]')
    if !empty(l:mtgt) && !has_key(l:seen, l:mtgt[1])
      if empty(l:base_l) || stridx(tolower(l:mtgt[1]), l:base_l) >= 0
        let l:seen[l:mtgt[1]] = 1
        call add(l:items, {'word': l:mtgt[1], 'menu': '[target]', 'kind': 't'})
      endif
    endif
  endfor

  " 3. GNU Make built-in functions, directives & standard variables
  for l:k in s:make_keywords
    if !has_key(l:seen, l:k.word) && (empty(l:base_l) || stridx(tolower(l:k.word), l:base_l) >= 0)
      let l:seen[l:k.word] = 1
      call add(l:items, l:k)
    endif
  endfor

  return l:items
endfunction

setlocal completefunc=MakefileComplete

" Ctrl+Space triggers Makefile autocomplete immediately
inoremap <buffer> <silent> <C-Space> <C-x><C-u>
inoremap <buffer> <silent> <C-@>     <C-x><C-u>

" Auto-popup while typing 2+ chars (or after '$(' / '.') in Insert mode
augroup MakefileAutoComplete
  autocmd! * <buffer>
  autocmd TextChangedI <buffer> call s:MaybeTriggerMakeComplete()
augroup END

function! s:MaybeTriggerMakeComplete() abort
  if pumvisible()
    return
  endif
  let l:col = col('.') - 1
  if l:col < 2
    return
  endif
  let l:before = getline('.')[0 : l:col - 1]
  if l:before =~# '[A-Za-z0-9_.-]\{2\}$'
    call feedkeys("\<C-x>\<C-u>", 'n')
  endif
endfunction

" Confirm snippet item with Enter and auto-expand if it's a vsnip snippet
imap <buffer> <expr> <CR> pumvisible() ? (vsnip#expandable() ? "\<C-y>\<Plug>(vsnip-expand)" : "\<C-y>") : "\<CR>"
