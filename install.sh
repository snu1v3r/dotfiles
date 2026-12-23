#!/usr/bin/env bash
if [ -f "${HOME}/.local/bin/helper-functions.sh" ]; then
	source "${HOME}/.local/bin/helper-functions.sh"
else
	if [ -x "$(command -v curl)" ]; then
		source <(curl -s https://raw.githubusercontent.com/snu1v3r/dotfiles/${BRANCH:-main}/local/bin/helper-functions.sh)
	else
		if [ -x "$(command -v wget)" ]; then
			source <(wget -qO- https://raw.githubusercontent.com/snu1v3r/dotfiles/${BRANCH:-main}/local/bin/helper-functions.sh)
		else
			echo "Neither curl or wget are found. Fix and try again"
			exit
		fi
	fi
fi
log_info "Cloning Dotfiles..."
if ! command -v git &>/dev/null ; then
    log_info "Installing git..."
    install_packages git
fi
rm -rf ~/.local/share/dotfiles/

git clone -b "${BRANCH:-main}" --recurse-submodules --shallow-submodules https://github.com/snu1v3r/dotfiles.git ~/.local/share/dotfiles >/dev/null

git -C "${HOME}/.local/share/dotfiles" remote set-url origin git@github.com:/snu1v3r/dotfiles.git

log_info "Installation of individual scripts starting..."

log_info "Distribution used is: ${DISTRO}"

# Install everything
for f in ~/.local/share/dotfiles/install/*.sh; do
  log_info "Starting $f"
  # Set trap before sourcing
  trap 'log_error $0:$LINENO $?' ERR
  source "$f"
done

log_info "Installation finished."

gum confirm "Reboot to apply all settings?" && sudo reboot
