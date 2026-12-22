#!/usr/bin/env bash
if [ ! "${PROFILE}" = "headless" ]; then
    # install_packages alacritty playerctl pamixer playerctl pavucontrol wireplumber qalculate-gtk \
	# nautilus is used because it supports dark mode
    install_packages alacritty playerctl pamixer playerctl pavucontrol wireplumber qalculate-gtk \
        vlc nautilus evince imv kitty gvfs gvfs-smb gvfs-nfs

    case "${DISTRO}" in
        "arch")
            install_packages brave-bin \
                clipse sushi \
                networkmanager wireguard-tools
			if [ ! "${DISPLAYMANAGER}" = "gnome" ] && [ ! "${DISPLAYMANAGER}" = "niri" ]; then
                install_packages fcitx5 fcitx5-configtool fcitx5-gtk fcitx5-qt network-manager-applet
			fi
            ;;
        "debian"|"ubuntu")
            install_packages network-manager gnome-sushi fcitx5-config-qt flameshot \
				network-manager-openvpn-gnome network-manager-openvpn
            ;;
    esac

    sudo systemctl enable NetworkManager.service

    if [ "$PROFILE" = "main" ]; then
        # install_packages keepassxc brightnessctl gnome-keyring thunderbird
        install_packages keepassxc nirius brightnessctl gnome-keyring
        case "${DISTRO}" in
            "arch")
                install_packages nextcloud-client qt5-wayland
                ;;
            "debian"|"ubuntu")
                install_packages nextcloud-desktop
                ;;
        esac
    fi

    # Needed to pre-install keepassxc plugin in brave-bin
    if command -v keepassxc &>/dev/null && [ -f /opt/brave-bin/brave ]; then
        sudo mkdir -p /opt/brave-bin/extensions
        echo '{ "external_update_url": "https://clients2.google.com/service/update2/crx" }' | sudo tee /opt/brave-bin/extensions/oboonakemofpalcgghocfoadofidjkkk.json
    fi
fi


