" ロケールが壊れていても vim だけは UTF-8 で扱えるようにするための保険。
" macOS の ssh が LC_CTYPE="UTF-8"（Linux に存在しないロケール名）を送ってくると
" 環境が C ロケールに落ちるため、それに引きずられないよう明示しておく。
set encoding=utf-8
set fileencodings=utf-8,cp932,euc-jp,latin1
scriptencoding utf-8

set nocompatible
syntax on

" ---------------------------------------------------------------------------
" OSC 52 でヤンクを接続元のクリップボードへ送る
"
" ヘッドレスなサーバ（X も Wayland も無い）では Ubuntu の vim.basic が
" -clipboard -X11 でビルドされているため + レジスタが機能せず、ヤンクしても
" どこにも入らない。そこで OSC 52 エスケープシーケンスを端末に直接投げ、
" 接続元の端末（Mac の Alacritty など）にクリップボードを書かせる。
"
" tmux を挟む場合は tmux 側の中継が必要なので .tmux.conf で
" `set -g set-clipboard on` にしてあること（既定の external では届かない）。
" ---------------------------------------------------------------------------

" 端末に書けない環境（GUI 版や DISPLAY のある環境）では何もしない
if has('gui_running') || !exists('*echoraw')
  finish
endif

" OSC 52 のペイロード上限。これを超えると端末側が黙って捨てるので事前に弾く。
let s:osc52_limit = 74994

function! s:Osc52Yank(text) abort
  let l:b64 = substitute(system('base64', a:text), '\n', '', 'g')
  if v:shell_error
    return
  endif
  if len(l:b64) > s:osc52_limit
    echohl WarningMsg
    echomsg 'OSC 52: 内容が大きすぎるためクリップボードへ送りませんでした'
    echohl None
    return
  endif
  call echoraw("\<Esc>]52;c;" . l:b64 . "\<C-g>")
endfunction

augroup Osc52Yank
  autocmd!
  " 削除(d/x/c)まで送るとクリップボードが荒れるので、明示的なヤンクだけ対象にする。
  " レジスタ指定なし・+・* のときだけ送る（"ay のような個別レジスタは対象外）。
  autocmd TextYankPost *
        \ if v:event.operator ==# 'y'
        \     && index(['', '+', '*'], v:event.regname) >= 0 |
        \   call s:Osc52Yank(join(v:event.regcontents, "\n")) |
        \ endif
augroup END
