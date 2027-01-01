#! /usr/bin/env bash

# Exit on any error
set -e

update_system=true
case "${1:-}" in
	"")
		;;
	"--no-update")
		update_system=false
		;;
	"--help"|"-h")
		echo "Usage: $0 [--no-update]"
		echo "  --no-update  Skip updating the system with pacman"
		exit 0
		;;
	*)
		echo "Unknown option: $1"
		echo "Usage: $0 [--no-update]"
		exit 1
		;;
esac

# Clear screen and print logo
clear
cat << "EOF"

  ███████╗████████╗███████╗ ██████╗  ██████╗ ██████╗  ██████╗  ██████╗ 
  ██╔════╝╚══██╔══╝██╔════╝██╔════╝ ██╔════╝ ╚════██╗██╔═████╗██╔═████╗
  ███████╗   ██║   █████╗  ██║  ███╗██║  ███╗ █████╔╝██║██╔██║██║██╔██║
  ╚════██║   ██║   ██╔══╝  ██║   ██║██║   ██║██╔═══╝ ████╔╝██║████╔╝██║
  ███████║   ██║   ███████╗╚██████╔╝╚██████╔╝███████╗╚██████╔╝╚██████╔╝
  ╚══════╝   ╚═╝   ╚══════╝ ╚═════╝  ╚═════╝ ╚══════╝ ╚═════╝  ╚═════╝ 

  Arch Linux setup tool

EOF

# Update the system unless explicitly disabled
if $update_system; then
	echo "Updating system..."
	sudo pacman -Syu
else
	echo "Skipping system update"
fi

# Install yay AUR helper if not present
if ! command -v yay &> /dev/null; then
	echo "Not found yay AUR helper"
	echo "Installing yay AUR helper..."
	sudo pacman -S --needed git base-devel --noconfirm
	git clone https://aur.archlinux.org/yay.git
	cd yay
	echo "Building yay..."
	makepkg -si --noconfirm
	cd ..
	prune_packages
	rm -rf yay
else
	echo "yay is already installed"
fi

# Import utility funtions
source $PWD/scripts/arch/utils.sh

# Import package list
source $PWD/scripts/arch/packages.conf

# Import essential configurations
source $PWD/scripts/arch/configurations.conf

# Install packages by category
echo "Installing system utilities..."
install_packages "${SYSTEM_UTILS[@]}"

# Load cached selections
cached_selections_file=~/.cache/MySysConfig/selections.conf
if [ ! -e $cached_selections_file ]; then
	echo "Not found cached selections file"
	echo "Creating a new one..."
	mkdir -p $(dirname $cached_selections_file)
	touch $cached_selections_file
else
	source $cached_selections_file
fi

if [ ! -v DESKTOP_ENVIRONMENT ]; then
	PS3="Choose what DE you are using: "
	options=("GNOME" "Others")
	select choice in "${options[@]}"; do
		case $choice in
			"GNOME"|"Other")
				DESKTOP_ENVIRONMENT=$choice
				echo "DESKTOP_ENVIRONMENT=${choice}" >> $cached_selections_file
				break
				;;
			*)
				echo "Invalid option. Please try again."
				;;
		esac
	done
fi

case $DESKTOP_ENVIRONMENT in 
	"GNOME")
		echo "Installing GNOME utilities..."
		install_packages "${GNOME_UTILS[@]}"
		;;
	"Others")
		echo "Nothing to install!"
		;;
esac

echo "Installing hyprland utilities..."
install_packages "${HYPRLAND_UTILS[@]}"

echo "Installing development tools..."
install_packages "${DEV_TOOLS[@]}"

echo "Installing AI tools..."
install_packages "${AI_TOOLS[@]}"

echo "Installing input method..."
install_packages "${INPUT_METHOD[@]}"

echo "Installing common applications..."
install_packages "${COMMON_APPS[@]}"

echo "Installing fonts..."
install_packages "${FONTS[@]}"

echo "Installing themes..."
install_packages "${THEMES[@]}"

echo "Pruning unnecessary packages..."
prune_packages

shopt -s dotglob nullglob
local_bins=($PWD/bin/*)
shopt -u dotglob nullglob
target_local_bin="$HOME/.local/bin"
echo "Installing local binaries..."
if [ ! -e $target_local_bin ]; then
	mkdir -p $target_local_bin
fi

for bin in "${local_bins[@]}"; do
	bin_name=$(basename $bin)
	bin_name_no_ext="${bin_name%%.*}"
	target_bin="$target_local_bin/$bin_name_no_ext"
	if [ -e $target_bin ] && [ ! -L $target_bin ]; then
		echo "Backing up existing binary $bin_name..."
		mv $target_bin "${target_bin}_backup"
	fi

	if [ ! -e $target_bin ]; then
		echo "Installing binary $bin_name..."
		ln -s $bin $target_bin
	fi
done

# Start custom services
echo "Starting installed system services..."
sudo systemctl enable --now "${SYSTEM_SERVICES[@]}"
systemctl --user enable --now "${USER_SERVICES[@]}"

# Link configuration files
for config in "${DOT_CONFIGS[@]}"; do
	src=$PWD/$config
	des=~/.config/$config
	bak=~/.config/${config}_backup

	echo "Linking $config configuration..."
	link_config $src $des $bak
done

echo "Linking typst packages..."
link_config $PWD/typst ~/.local/share/typst ~/.local/share/typst_bak

echo "Linking mimeapps"
link_config $PWD/xdg-terminals.list ~/.config/xdg-terminals.list ~/.config/xdg-terminals.list.bak
