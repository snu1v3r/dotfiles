#!/usr/bin/env bash
if ! command -v gum &>/dev/null ; then
    log_info "Installing gum..."
	case "${DISTRO}" in
		"debian"|"kali"|"ubuntu")
			install_packages jq
			GUMTAG=$(wget -qO- https://api.github.com/repos/charmbracelet/gum/releases/latest | jq -r .tag_name | cut -c2-)
			wget -q -O /tmp/gum.deb "https://github.com/charmbracelet/gum/releases/download/v${GUMTAG}/gum_${GUMTAG}_amd64.deb"
			sudo dpkg -i /tmp/gum.deb
			rm /tmp/gum.deb
			;;
		*)
			install_packages jq gum
			;;
	esac
fi

if [ -f "${HOME}/install.conf" ]; then
    log_info "Continuing from previous install taking settings form install.conf"
	# disables message on file doesn't exist
	# shellcheck disable=SC1091
    source "${HOME}/install.conf"
else
    # Configure identification
    echo -e "\nEnter identification for git and autocomplete..."
    USER_NAME=$(gum input --placeholder "Enter full name" --prompt "Name [${USER}]> ")
	if [ "${USER_NAME}" = "" ]; then
		USER_NAME="${USER}"
	fi
    USER_EMAIL=$(gum input --placeholder "Enter email address" --prompt "Email [${USER_NAME}@github.com]> ")
	if [ "${USER_EMAIL}" = "" ]; then
		USER_EMAIL="${USER_NAME}@github.com"
	fi
    log_info "Installing for user: $USER_NAME"
    log_info "Using e-mail: $USER_EMAIL"

    # Select profile
    if [ "$PROFILE" = "" ]; then
      RESULT=$(gum choose Main BaseVM Headless --header="Select the target profile:")
      if [ "$RESULT" = "" ]; then
        PROFILE="main"
      else
        PROFILE=${RESULT,,} # This lowercases the argument
      fi
    fi

    log_info "The following profile is used: $PROFILE"

	# Select passwordless login
	if [ ! "${PROFILE}" = "main" ]; then
		if gum confirm "Passwordless login?" --default="no";  then
			log_info "Passwordless login selected"
			case "${DISTRO}" in
				"ubuntu"|"debian")
					AGETTY_PATH=/usr/sbin/agetty
					;;
				"*")
					AGETTY_PATH=/usr/bin/agetty
					;;
			esac
			sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
			sudo tee /etc/systemd/system/getty@tty1.service.d/override.conf >/dev/null <<- EOF
			[Service]
			ExecStart=
			ExecStart=-$AGETTY_PATH --autologin $USER --noclear %I \$TERM
			EOF
		fi
	fi

	# Select DM
	if [ "${DISTRO}" = "arch" ] && [ ! "${PROFILE}" = "headless" ]; then
		RESULT=$(gum choose Hyprland Niri Plasma Gnome --header="Select Displaymanager:")
		if [ "${RESULT}" = "" ]; then
			DISPLAYMANAGER="hyprland"
		else
			DISPLAYMANAGER=${RESULT,,}
		fi
		log_info "The following displaymanager is used: $DISPLAYMANAGER"
	fi

    if [ ! "${PROFILE}" = "headless" ]; then
        # Select target resolution
        RESOLUTION=$(gum choose "3440x1440" "2880x1800" "2560x1440" "1920x1080" "MULTI" --header="Select the target resolution:")
        log_info "The following resolution is used: $RESOLUTION"
    fi
    tee "${HOME}/install.conf" &>/dev/null <<- EOF
	USER_NAME=${USER_NAME}
	USER_EMAIL=${USER_EMAIL}
	PROFILE=${PROFILE}
	RESOLUTION=${RESOLUTION}
	DISPLAYMANAGER=${DISPLAYMANAGER}
	EOF
fi
