#!/usr/bin/env bash

set -e # Exit on any non-zero exit code

RED='\033[0;31m'
#GREEN='\033[0;32m'
ORANGE='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

HEADER="[   ] "
INFO="${BLUE}${HEADER}${NC}"
DONE="${PURPLE}${HEADER}${NC}"
WARN="${ORANGE}${HEADER}${NC}"
ERR="${RED}${HEADER}${NC}"

install_nix='yes'
use_nix='yes'

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
nix_profile='/nix/var/nix/profiles/default'

nix_cmd() {
  nix --extra-experimental-features 'nix-command flakes' "$@"
}

load_nix() {
  if [[ ! "$(command -v nix)" && -r "${nix_profile}/etc/profile.d/nix-daemon.sh" ]]; then
    # shellcheck source=/dev/null
    . "${nix_profile}/etc/profile.d/nix-daemon.sh"
  fi
  [[ "$(command -v nix)" ]]
}

POSITIONAL_ARGS=()

while [[ $# -gt 0 ]]; do
  case $1 in
    --skip-nix)
      install_nix=''
      shift
      ;;
    --no-nix)
      install_nix=''
      use_nix=''
      shift
      ;;
    -*)
      echo "Unknown option $1"
      exit 1
      ;;
    *)
      POSITIONAL_ARGS+=("$1")
      shift
      ;;
  esac
done

set -- "${POSITIONAL_ARGS[@]}"

if [[ ! "$(command -v zsh)" ]]; then
  echo -e "${ERR}zsh not found! Install zsh via the system's package manager."
  exit 2
fi

configdir="${XDG_CONFIG_HOME:-$HOME/.config}"
if [[ ! -d "${configdir}" ]]; then
    echo -e "${WARN}$configdir missing. Creating."
    mkdir -p "${configdir}"
fi

if [[ $use_nix ]] && ! load_nix; then
    if [[ ! $install_nix ]]; then
        echo -e "${ERR}nix not found! Drop --skip-nix to install it, or use --no-nix."
        exit 2
    fi

    echo -e "${INFO}Installing nix..."
    sh <(curl https://nixos.org/nix/install \
        --proto '=https' --tlsv1.2 -L \
        ) --daemon

    # The installer only sets up new shells
    if ! load_nix; then
        echo -e "${ERR}nix was installed but can't be loaded. Open a new shell and re-run."
        exit 2
    fi
fi

mkdir -p ~/.local

echo -e "${INFO}Running stow..."
if [[ $use_nix ]]; then
    nix_cmd shell "${repo}#bvkt-base" -c stow -d "${repo}" -t ~ dotfiles
else
    stow -d "${repo}" -t ~ dotfiles
fi

if [[ $use_nix ]]; then
    echo -e "${INFO}Installing packages via nix..."
    nix_cmd profile add "${repo}#bvkt-base"
fi

if [[ ! -d ~/.tmux/plugins/tpm ]]; then
    echo -e "${INFO}Installing tpm..."
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

echo -e "${INFO}Changing default shell to $(which zsh)..."
chsh -s "$(which zsh)"

echo -e "${DONE}Done! Run ${CYAN}'exec zsh'${NC} to reload."
