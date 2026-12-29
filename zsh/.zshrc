# ---------- Completion ----------
export ZSH_DISABLE_COMPFIX=true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR"

# ---------- Spaceship ----------
# Prevent venv activate scripts from modifying the prompt
## Before: source "$HOME/git/zsh/ohmyzsh/oh-my-zsh.sh"
source "$HOME/.spaceshiprc.zsh"
export VIRTUAL_ENV_DISABLE_PROMPT=1
export UV_VIRTUAL_ENV_DISABLE_PROMPT=1


# ---------- Oh My Zsh ----------
ZSH_THEME="spaceship"
plugins=(git vi-mode sudo)
source "$HOME/git/zsh/ohmyzsh/oh-my-zsh.sh"

# ---------- Aliases ----------
[[ -f "$HOME/.zsh_aliases" ]] && source "$HOME/.zsh_aliases"

# ---------- Terraform: lazy completion ----------
_ensure_bashcompinit() { (( $+functions[bashcompinit] )) || { autoload -U +X bashcompinit && bashcompinit; } }
_terraform_lazy_comp() {
  _ensure_bashcompinit
  complete -o nospace -C /usr/bin/terraform terraform
  compdef _bash_complete terraform
}
compdef _terraform_lazy_comp terraform

# ---------- jump ----------
__jump_chpwd() { jump chdir }
typeset -gaU chpwd_functions
chpwd_functions+=(__jump_chpwd)
j() { local dir; dir="$(jump cd "$@")"; [[ -d $dir ]] && cd "$dir"; }

# ---------- PATH ----------
# Must come before venv auto-activation so .venv/bin ends up first on PATH.
export PATH=$HOME/.npm-global/bin:$PATH
export PATH=$HOME/bin:$PATH
export PATH=$HOME/.screenlayout:$PATH

# ---------- Auto-activate venv ----------
# On every directory change, find the nearest .venv/venv in $PWD or a parent:
# same as the active one -> nothing; different -> switch; none -> deactivate.
autoload -Uz add-zsh-hook
auto_vrun() {
  local dir=$PWD venv=
  while true; do
    if   [[ -f $dir/.venv/bin/activate ]]; then venv=$dir/.venv; break
    elif [[ -f $dir/venv/bin/activate  ]]; then venv=$dir/venv;  break
    fi
    [[ $dir == / ]] && break
    dir=${dir:h}
  done
  # already the active one -> nothing to do
  [[ -n $venv && -n $VIRTUAL_ENV && ${venv:A} == ${VIRTUAL_ENV:A} ]] && return
  # leaving / switching: drop the old one
  (( $+functions[deactivate] )) && deactivate > /dev/null 2>&1
  # entering: activate the nearest one
  [[ -n $venv ]] && source $venv/bin/activate > /dev/null 2>&1
}
add-zsh-hook chpwd auto_vrun
auto_vrun   # also handle the directory a new shell starts in

# Directory change hook
function chpwd() { emulate -L zsh; ls -lh }

# ---------- zsh-users plugins ----------
[[ -r "$ZSHUSERS/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$ZSHUSERS/zsh-autosuggestions/zsh-autosuggestions.zsh"
bindkey '^ ' autosuggest-accept
bindkey '^j' autosuggest-execute

[[ -r "$ZSHUSERS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$ZSHUSERS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# ---------- Secrets ----------
[[ -f "$HOME/.secrets/dev_env" ]] && source "$HOME/.secrets/dev_env"

# ---------- NVM ----------
export NVM_DIR="$HOME/.nvm"
# --no-use skips nvm's own activation of the default Node, which slows down every
# new shell. The lines below put that version on PATH instead.
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use
() {
  [[ -r $NVM_DIR/alias/default ]] || return 0
  local want=${"$(<$NVM_DIR/alias/default)"#v}
  local found=($NVM_DIR/versions/node/v${want}(|.*)(Nn/))
  if (( $#found )); then
    export PATH=${found[-1]}/bin:$PATH
  else
    print -u2 "zshrc: no installed Node matches nvm's default '$want' (set it to a version number)"
  fi
}
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# ---------- Misc ----------
FHAPT_NOREPOLIST=0
export NODE_OPTIONS="--no-warnings"

# ---------- uv ----------
. "$HOME/.local/bin/env"

# ---------- bw-unlock ----------
bw-unlock() {
  local bw_status=$(bw status | grep -o '"status":"[^"]*' | grep -o '[^"]*$')
  if [ "$bw_status" = "unauthenticated" ]; then
    echo "Not logged in. Initiating login..."
    bw login
  fi
  echo "Unlocking vault..."
  local session_key=$(bw unlock --raw)
  if [ $? -ne 0 ] || [ -z "$session_key" ] || [[ "$session_key" == *"ERROR"* ]]; then
    unset BW_SESSION
    echo "Unlocking failed. Try 'bw logout' then 'bw login'."
  else
    export BW_SESSION="$session_key"
    echo "Vault unlocked."
  fi
}


# Load secrets
[ -f "$HOME/.secrets/.env" ] && source "$HOME/.secrets/.env"


# Claude Code: always start on Sonnet (overrides /model saves)
export ANTHROPIC_MODEL=sonnet
