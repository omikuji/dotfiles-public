# .bashrc / .bash_profile はここから source しないこと。
# 以前は読んでいたが、sdkman-init.sh が二重に走って zsh の起動が 1.3s → 0.14s ぶん
# 遅くなっていた。PATH も同じ要素が何周も積み上がる。
# zsh に必要なものは .zshenv / .zprofile / この .zshrc に揃っている。

REPORTTIME=3

# PATH・fpath に同じ要素を積まない(先勝ち)。インストーラが同じ行を何度も
# 書き足しても重複しなくなる。fpath が短いと compinit も速い。
# scalar の PATH= 代入では一意化が効かないので、末尾でもう一度かけている。
typeset -U path fpath manpath cdpath

setopt HIST_IGNORE_DUPS       
setopt HIST_IGNORE_ALL_DUPS   
setopt HIST_FIND_NO_DUPS      
setopt HIST_REDUCE_BLANKS     
setopt HIST_NO_STORE          
setopt HISTVERIFY             
setopt APPEND_HISTORY         
setopt EXTENDED_HISTORY       
setopt HIST_EXPIRE_DUPS_FIRST 
setopt HIST_NO_FUNCTIONS      
setopt INC_APPEND_HISTORY     
setopt SHARE_HISTORY          
unsetopt HIST_VERIFY          

HISTFILE=$HOME/.zsh_history
HISTSIZE=1000000
SAVEHIST=100000000
PATH=${PATH}:~/bin
HISTTIMEFORMAT="[%Y/%M/%D %H:%M:%S] "

autoload -U compinit promptinit
compinit -C
# 補完ダンプをコンパイルしておく(compinit の読み込みが約 23ms → 17ms)。
if [[ ! -f ~/.zcompdump.zwc || ~/.zcompdump -nt ~/.zcompdump.zwc ]]; then
  zcompile -R ~/.zcompdump
fi

zstyle ':completion::complete:*' use-cache true
zstyle ':completion:*:default' menu select=1

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

autoload colors
zstyle ':completion:*' list-colors "${LS_COLORS}"

zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([%0-9]#)*=0=01;31'

zstyle ':completion:*:sudo:*' command-path /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin /usr/X11R6/bin

autoload -U zcalc
autoload zed

autoload history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end

bindkey -v

PROMPT="[%n@%m %~]%(!.#.$) "

LISTMAX=1000

WORDCHARS="$WORDCHARS|:"

setopt AUTO_MENU
setopt AUTO_CD
setopt AUTO_NAME_DIRS
unsetopt AUTO_REMOVE_SLASH
setopt AUTO_LIST
setopt AUTO_PARAM_KEYS
setopt PROMPT_SUBST
setopt AUTO_RESUME
setopt rm_star_silent
setopt MARK_DIRS
unsetopt RM_STAR_WAIT
setopt SUN_KEYBOARD_HACK
setopt EXTENDED_GLOB
setopt LIST_TYPES
setopt NO_BEEP
setopt ALWAYS_LAST_PROMPT
setopt CDABLE_VARS
setopt AUTO_PARAM_SLASH
setopt AUTO_PUSHD
setopt CORRECT
unsetopt complete_aliases
unsetopt GLOB_DOTS
setopt LIST_PACKED
setopt PUSHD_IGNORE_DUPS
setopt NO_LIST_BEEP
unsetopt IGNORE_EOF
setopt NOTIFY
setopt MULTIOS
setopt NUMERIC_GLOB_SORT
unsetopt NOCLOBBER
setopt MAGIC_EQUAL_SUBST
setopt PRINT_EIGHT_BIT
setopt TRANSIENT_RPROMPT
unsetopt PRINT_EXIT_VALUE
setopt BRACE_CCL
setopt NO_CHECK_JOBS
setopt NO_PROMPTCR
setopt SHORT_LOOPS
unsetopt XTRACE
unsetopt AUTOREMOVESLASH
unsetopt CHASE_LINKS
setopt FUNCTION_ARGZERO
setopt NO_FLOW_CONTROL
setopt INTERACTIVE_COMMENTS
unsetopt SINGLE_LINE_ZLE
setopt COMPLETE_IN_WORD
setopt NO_TIFY

bindkey "^U" backward-kill-line

function cdup() {
  echo
  cd ..
  zle reset-prompt
}
zle -N cdup
bindkey '^^' cdup

zmodload zsh/complist
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char

# git の情報をプロンプトに出す。vcs_info と同じ表示を、git の起動 2 回で作る
# (vcs_info は 8 回起こすので macOS では毎プロンプト 100ms かかっていた)。
# psvar: 1=リポジトリ名 2=ブランチ 3=未ステージ印 4=ステージ済み印 5=進行中の操作
__git_prompt() {
  psvar=()
  local -a loc
  loc=(${(f)"$(git rev-parse --show-toplevel --absolute-git-dir 2>/dev/null)"})
  (( $#loc == 2 )) || return
  local top=$loc[1] gitdir=$loc[2] branch='' action=''

  # ブランチも進行中の操作も .git 配下を読めば分かる(git を起こさない)
  if [[ -d $gitdir/rebase-merge ]]; then
    action='rebase-i'; [[ -r $gitdir/rebase-merge/head-name ]] && branch=${"$(<$gitdir/rebase-merge/head-name)":t}
  elif [[ -d $gitdir/rebase-apply ]]; then
    action='rebase';   [[ -r $gitdir/rebase-apply/head-name ]] && branch=${"$(<$gitdir/rebase-apply/head-name)":t}
  elif [[ -f $gitdir/MERGE_HEAD ]];       then action='merge'
  elif [[ -f $gitdir/CHERRY_PICK_HEAD ]]; then action='cherry-pick'
  elif [[ -f $gitdir/REVERT_HEAD ]];      then action='revert'
  elif [[ -f $gitdir/BISECT_LOG ]];       then action='bisect'
  fi
  if [[ -z $branch && -r $gitdir/HEAD ]]; then
    local head="$(<$gitdir/HEAD)"
    if [[ $head == ref:* ]]; then branch=${head##*/}; else branch="#${head[1,7]}"; fi
  fi

  # 未追跡ファイルは印を付けない(vcs_info の既定と揃える)
  local staged='' unstaged='' l
  for l in ${(f)"$(git status --porcelain 2>/dev/null)"}; do
    [[ $l[1] == '?' ]] && continue
    [[ $l[1] != ' ' ]] && staged='+'
    [[ $l[2] != ' ' ]] && unstaged='-'
  done
  psvar=("${top:t}" "$branch" "$unstaged" "$staged" "$action")
}

precmd() { __git_prompt }
# psvar: 1=リポジトリ名 2=ブランチ 3=未ステージ(-) 4=ステージ済み(+) 5=進行中の操作
RPROMPT='%(1V.%F{5}[%fgit%F{5}]%F{5}[%f%1v%F{5}]%F{5}[%F{2}%2v%(5V.%F{3}|%F{1}%5v.)%F{5}]%f%F{1}%3v%f%F{6}%4v%f.)'

export LSCOLORS=gxfxcxdxbxegedabagacad

if [[ $OSTYPE == darwin* ]]; then
  # for mac
  alias ls='ls -G'
  alias firefox='open -a /Applications/Firefox.app'
  alias chrome='open -a "Google Chrome"'
else
  # for linux
  alias ls='ls --color'
  alias grep='grep --color=auto'
  alias fgrep='fgrep --color=auto'
  alias egrep='egrep --color=auto'
fi

if type trash-put &> /dev/null
then
  alias rm=trash-put
fi

if type nvim &> /dev/null
then
  export EDITOR="nvim"
  alias vi='nvim'
fi

export SDKMAN_DIR="$HOME/.sdkman"
export PATH="$HOME/bin:$PATH"
# sdkman-init.sh は 22 本のスクリプトを読むので、起動時に source すると約 0.5s かかる
# (以前は .bash_profile 経由と合わせて二重に読んでいて、zsh の起動が 1.3s あった)。
# JAVA_HOME と PATH はここで直接張れば java / javac は普通に動くので、
# sdkman 本体は sdk コマンドを叩いたときだけ読み込む。
if [[ -d "$SDKMAN_DIR/candidates/java/current" ]]; then
  export JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
  export PATH="$JAVA_HOME/bin:$PATH"
fi
if [[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
  sdk() {
    unfunction sdk
    source "$SDKMAN_DIR/bin/sdkman-init.sh"
    sdk "$@"
  }
fi

# PATH for Mac
if [[ $OSTYPE == darwin* ]]; then
  # psql
  export PATH=/opt/homebrew/opt/libpq/bin:$PATH
  # nodebrew
  export PATH=$HOME/.nodebrew/current/bin:$PATH
  # mysql
  export PATH=/opt/homebrew/opt/mysql-client/bin:$PATH
fi

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/google-cloud-sdk/path.zsh.inc"; fi

# gcloud の補完定義は bashcompinit 経由で約 27ms かかる。
# gcloud / gsutil / bq で最初に Tab を押したときだけ読み込む。
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then
  _gcloud_lazy_completion() {
    unfunction _gcloud_lazy_completion
    source "$HOME/google-cloud-sdk/completion.zsh.inc"
    _main_complete
  }
  compdef _gcloud_lazy_completion gcloud gsutil bq
fi

bindkey "^P" history-beginning-search-backward-end
bindkey "^N" history-beginning-search-forward-end

bindkey '^R' history-incremental-pattern-search-backward
bindkey '^S' history-incremental-pattern-search-forward

export GIT_PAGER=cat

# ssh が(異常終了を含め)戻ってきたら、相手側アプリが残したマウス追跡モードを必ず解除する。
# 接続が先に切れると、tmux などの後始末(マウス追跡 OFF)が届かず、次の入力に
# ^[[<35;66;35M... のようなマウスイベントが流れ込むため。
# scp / rsync / git は ssh バイナリを直接呼ぶのでこの関数を通らない。
# [[ -t 1 ]]: `ssh host cat x > file` のようにリダイレクトしたときエスケープ列を混入させない。
ssh() {
  command ssh "$@"
  local rc=$?
  [[ -t 1 ]] && printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l'
  return $rc
}

# マシン固有・秘密の設定は ~/.zshrc.local に書く(このリポジトリには入れない)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# PATH をいじり終えたので、重複をここで最終的に落とす(冒頭の宣言を参照)。
typeset -U path fpath manpath cdpath
