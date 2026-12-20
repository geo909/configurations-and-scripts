# ---------- Prompt order ----------
SPACESHIP_PROMPT_ORDER=(
  venv          # python virtualenv (only shown when active)
  git           # git branch, sha, status — on same line as venv if active
  line_sep      # newline
  user          # username
  host          # @hostname
  dir           # current directory
  #line_sep      # newline
  char          # > prompt character
)

SPACESHIP_RPROMPT_ORDER=()   # nothing on the right

# ---------- General ----------
SPACESHIP_PROMPT_ADD_NEWLINE=false  # line_sep handles the gap; ADD_NEWLINE would double it

# ---------- User ----------
SPACESHIP_USER_SHOW=false
SPACESHIP_USER_PREFIX=""            # default is that annoyting "with"
SPACESHIP_USER_SUFFIX=""            # no space after user; host will add "@"

# ---------- Host ----------
SPACESHIP_HOST_SHOW=false
SPACESHIP_HOST_PREFIX="@"
SPACESHIP_HOST_SUFFIX=""            # space comes from dir prefix

# ---------- Dir ----------
SPACESHIP_DIR_PREFIX=""
SPACESHIP_DIR_SUFFIX=""
SPACESHIP_DIR_TRUNC=0               # show full path
SPACESHIP_DIR_TRUNC_REPO=false
# Colours are ANSI names/numbers on purpose: they follow the terminal palette, so they stay
# readable in light and dark mode (palettes in bin/auto-theme, README "Colours").
SPACESHIP_DIR_COLOR="yellow"

# ---------- Git ----------
SPACESHIP_GIT_PREFIX=""
SPACESHIP_GIT_BRANCH_COLOR="blue"       # prussian green
SPACESHIP_GIT_COMMIT_COLOR="8"          # bright black (dim)
SPACESHIP_GIT_COMMIT_SHOW=true

# ---------- Python ----------
SPACESHIP_PYTHON_SHOW=true

# ---------- Venv ----------
SPACESHIP_VENV_SHOW=true
SPACESHIP_VENV_GENERIC_NAMES=(virtualenv venv .venv)  # use parent dir name for these
SPACESHIP_VENV_PREFIX=" "          # or leave at default — irrelevant
SPACESHIP_VENV_SYMBOL="🐍-"
#SPACESHIP_VENV_SYMBOL="🪱 "
SPACESHIP_VENV_SUFFIX=" "
#SPACESHIP_VENV_COLOR="#006400" # Dark green
SPACESHIP_VENV_COLOR="green"

# ---------- Char ----------
SPACESHIP_CHAR_SYMBOL="> "
SPACESHIP_CHAR_SUFFIX=""
SPACESHIP_CHAR_COLOR_SUCCESS="yellow"
SPACESHIP_CHAR_COLOR_FAILURE="red"
SPACESHIP_CHAR_COLOR_SECONDARY="yellow"
