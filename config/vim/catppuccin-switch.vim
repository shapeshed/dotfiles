" Use the tmux flavour when available, otherwise read the desktop preference.
function! s:ApplyTheme() abort
  let flavour = empty($TMUX) ? '' : trim(system('tmux show-option -gqv @flavour'))
  if index(['mocha', 'latte'], flavour) < 0
    let light = executable('gsettings') && system('gsettings get org.gnome.desktop.interface color-scheme') =~# 'prefer-light'
    let flavour = light ? 'latte' : 'mocha'
  endif

  if has('nvim')
    let &background = flavour ==# 'latte' ? 'light' : 'dark'
    colorscheme catppuccin
  else
    unlet! g:colors_name
    execute 'colorscheme catppuccin_' . flavour
  endif
  redraw!
endfunction

" Wait for the next palette change in a background job so editing can continue.
function! s:Listen() abort
  let cmd = ['tmux', 'wait-for', 'palette-changed']
  if has('nvim')
    let s:listener = jobstart(cmd, {'on_exit': function('s:Changed')})
  else
    let s:listener = job_start(cmd, {'exit_cb': function('s:Changed')})
  endif
endfunction

" Register the next wait before refreshing so a second switch can wake us.
function! s:Changed(job, status, ...) abort
  if a:status == 0 && !v:dying
    call s:Listen()
    call s:ApplyTheme()
  endif
endfunction

if !empty($TMUX) && (has('nvim') || has('job')) && !exists('s:listener')
  call s:Listen()
endif
call s:ApplyTheme()
