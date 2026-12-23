#!/usr/bin/env bash

if [ ! "${PROFILE}" = "headless" ] && [ ! "${DISPLAYMANAGER}" = "niri" ]; then
    # This enables auto creation of modelines within X11
    tee "${HOME}/.profile" &>/dev/null <<- EOF
	COMPOSITOR=\$(loginctl show-session -p Type \$(loginctl list-sessions -o json | jq '.[0].session|tonumber') |cut -d= -f2)
	if [ "\${COMPOSITOR}" = "x11" ] && [ -f "\${HOME}/.setresolution.sh" ]; then
		\${HOME}/.setresolution.sh ${RESOLUTION}
	fi
	EOF
fi

# This enables loading an ssh-agent
tee "${HOME}/.zshenv" &>/dev/null <<EOF
#!/usr/bin/env zsh
# Loading the agent in the .zshenv makes it available during all sessions

if [ -z "\$SSH_AUTH_SOCK" ] ; then
    eval \$(ssh-agent -s) &>/dev/null
fi

# Putting zsh in the .config directory
export ZDOTDIR=\${HOME}/.config/zsh
export BASH_ENV=\${HOME}/.local/bin/helper-functions.sh
EOF

# Needed to update the agent socket on each ssh connection for tmux
mkdir -p "${HOME}/.ssh"
tee "${HOME}/.ssh/rc" &>/dev/null <<EOF
#!/bin/bash

# Fix SSH auth socket location so agent forwarding works with tmux.
if test "\${SSH_AUTH_SOCK}" ; then
  ln -sf "\${SSH_AUTH_SOCK}" ~/.ssh/ssh_auth_sock
fi
EOF

# Hyprland through the profile is only needed when SDDM is not used and we are on arch
if [ ! "${PROFILE}" = "main" ] && [ ! "${PROFILE}" = "headless" ]; then
	if [ "${DISPLAYMANAGER}" = "hyprland" ]; then
		tee -a "${HOME}/.zshenv" &>/dev/null <<- EOF
		# Loading Hyprland on boot
		if [ -f "/usr/bin/Hyprland" ]; then
			[[ -z \$DISPLAY && \$(tty) == /dev/tty1 ]] && exec Hyprland &>/dev/null
		fi
		EOF
	fi
	if [ "${DISPLAYMANAGER}" = "niri" ]; then
		tee -a "${HOME}/.zshenv" &>/dev/null <<- EOF
		# Loading Niri on boot
		if [ -f "/usr/bin/niri" ]; then
			[[ -z \$DISPLAY && \$(tty) == /dev/tty1 ]] && exec niri-session &>/dev/null
		fi
		EOF
	fi

fi
