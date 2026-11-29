#!/bin/bash

echo
echo "Note: This script is designed for new installs of Ubuntu 26.04 and flavors."
echo "If you already have a system with lots of custom repos, things may conflict."
echo "This script will execute in a few seconds unless you press Ctrl+Z to exit."
echo
sudo sleep 10 # sudo before sleep elevates this script to sudo privileges after the password prompt.

# Start with updates.
sudo apt update
sudo apt upgrade -y
sudo apt full-upgrade -y

# Important stuff that should be done first.
sudo apt install -y apt-transport-https # Needs to be installed on Ubuntu 26.04.
sudo apt install -y wget # Debian compatibility: Not included in Debian by default.
sudo apt install -y ca-certificates # Mono needs it, already installed on Ubuntu 26.04.
sudo apt install -y dirmngr # Mono needs it, already installed on Ubuntu 26.04.
sudo apt install -y gnupg # Mono needs it, already installed on Ubuntu 26.04.


# Create "~/.local/bin" and put some scripts there
# Ubuntu adds this to $PATH as long as it exists.
if [ ! -d "$HOME/.local/bin" ]; then
    mkdir "$HOME/.local/bin"
fi
if [ -f "update.sh" ]; then
    cp update.sh "$HOME/.local/bin/update"
fi
if [ -d "../all-distros" ]; then
    cp "../all-distros/clearlogs.sh" "$HOME/.local/bin/clearlogs"
    cp "../all-distros/clearswap.sh" "$HOME/.local/bin/clearswap"
fi
chmod -R 775 "$HOME/.local/bin"

# Add some useful aliases if there is not currently a .bash_aliases file.
if [ ! -f "$HOME/.bash_aliases" ]; then
    if [ -f "../all-distros/bash_aliases" ]; then
        cp "../all-distros/bash_aliases" "$HOME/.bash_aliases"
    fi
fi

arch="$(uname -m)"
if [[ "$arch" == "x86_64" || "$arch" == "amd64" ]]; then
    # Ubuntu dropped support for older SSL, but we need it for some apps.
    wget -O libssl1.1.deb "https://security.ubuntu.com/ubuntu/pool/main/o/openssl/libssl1.1_1.1.1f-1ubuntu2.24_amd64.deb"
    if [ ! -f "libssl1.1.deb" ]; then
        echo "Failed to download libssl1.1"
        exit 1
    fi
    sudo dpkg -i libssl1.1.deb
    sudo rm -f libssl1.1.deb
fi

# Wine stuff.
echo 'kernel.yama.ptrace_scope = 0' | sudo tee /etc/sysctl.d/10-ptrace.conf

# More updates.
sudo apt update
sudo apt upgrade -y
sudo apt full-upgrade -y


# These packages should be installed first.
sudo apt install -y vlc # Depends on a lot of *specific versions* of libraries
sudo apt install -y build-essential # Required dependency for many things, ex: dkms, compilers.
sudo apt install -y flatpak libflatpak0 # Used for installing other apps
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Misc libraries, I recommend keeping everything here.
# Many of these are already installed on Ubuntu, but we should
# install them manually just in case this is some other distro.
sudo apt install -y cpp
sudo apt install -y curl
sudo apt install -y dkms
sudo apt install -y flac
sudo apt install -y lame
sudo apt install -y libc++1
sudo apt install -y libcap2-bin
sudo apt install -y libcurl4-openssl-dev # Dotnet
sudo apt install -y libfaudio0 # Wine
sudo apt install -y libglib2.0-0
sudo apt install -y libgtk-3-0
sudo apt install -y libindicator7 # Chrome
sudo apt install -y libkrb5-dev # Dotnet
sudo apt install -y libopenal1
sudo apt install -y libsdl2-2.0-0 # Misc Steam games
sudo apt install -y libsdl2-ttf-2.0-0
sudo apt install -y libsdl-ttf2.0-0
sudo apt install -y libssl-dev # Dotnet
sudo apt install -y libtcmalloc-minimal4 # Portal 2
sudo apt install -y libxss1 # Chrome
sudo apt install -y mono-devel # The mono-complete package does not exist anymore.
sudo apt install -y net-tools # ifconfig
sudo apt install -y openjdk-8-jre
sudo apt install -y openjdk-17-jre
sudo apt install -y openjdk-21-jre
sudo apt install -y python3
sudo apt install -y python3-gpg # Dropbox
sudo apt install -y steam-devices # Steam devices
sudo apt install -y x264
if [[ "$arch" == "x86_64" || "$arch" == "amd64" ]]; then
    # Add i386 architecture for 32-bit libs if not already added (ex: Debian).
    # This is pretty much only needed for Steam :( everything else is 64-bit.
    sudo dpkg --add-architecture i386
    sudo apt update
    sudo apt install -y lib32z1
    sudo apt install -y lib32stdc++6
    sudo apt install -y libgtk2.0-0:i386 # Steam controller
    sudo apt install -y libxtst6:i386 # Steam controller
    sudo apt install -y steam-libs-i386
    sudo apt install -y steam-libs
fi

# Developer tools, useful for everyone, ex: for compiling software.
sudo apt install -y clang
sudo apt install -y cmake
sudo apt install -y gcc g++
sudo apt install -y git
sudo apt install -y pkg-config
sudo apt install -y scons
sudo apt install -y libasound2-dev
sudo apt install -y libgl1-mesa-dev
sudo apt install -y libglu1-mesa-dev
sudo apt install -y libglu-dev
sudo apt install -y libpulse-dev
sudo apt install -y libudev-dev
sudo apt install -y libwayland-dev
sudo apt install -y libx11-dev
sudo apt install -y libxcursor-dev
sudo apt install -y libxi-dev
sudo apt install -y libxinerama-dev
sudo apt install -y libxrandr-dev
sudo apt install -y yasm

if [[ "$arch" == "x86_64" || "$arch" == "amd64" ]]; then
    # GitKraken stuff.
    wget -O gitkraken.deb "https://release.gitkraken.com/linux/gitkraken-amd64.deb"
    sudo dpkg -i gitkraken.deb
    sudo rm -f gitkraken.deb
    # VS Code stuff.
    wget -O code.deb "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"
    sudo dpkg -i code.deb
    sudo rm -f code.deb
    # Chrome stuff.
    wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
    sudo dpkg -i google-chrome-stable_current_amd64.deb
    sudo rm -f google-chrome-stable_current_amd64.deb
fi

# Misc useful terminal stuff.
sudo apt install -y cmatrix
sudo apt install -y cowsay
sudo apt install -y dcfldd
sudo apt install -y ffmpeg
sudo apt install -y fortune-mod
sudo apt install -y htop
sudo apt install -y icoutils
sudo apt install -y mediainfo
sudo apt install -y fastfetch
sudo apt install -y pv
sudo apt install -y yt-dlp

# GNOME stuff.
if [ -f "/usr/bin/gnome-shell" ]; then
    sudo apt install -y gnome-core
    sudo apt install -y gnome-browser-connector
    sudo apt install -y gnome-shell-extensions
    sudo apt install -y gnome-tweaks
    sudo apt install -y gnome-software-plugin-flatpak
fi

# Install useful GUI programs via Flatpak.
for f in org.gimp.GIMP org.kde.kdenlive; do
    flatpak install flathub --noninteractive -y $f
done
if [[ "$arch" == "x86_64" || "$arch" == "amd64" ]]; then
    for f in com.discordapp.Discord com.obsproject.Studio com.slack.Slack io.github.flattool.Warehouse; do
        flatpak install flathub --noninteractive -y $f
    done
fi

# Install useful GUI programs via apt.
sudo apt install -y baobab
sudo apt install -y dconf-editor
sudo apt install -y gnome-system-monitor
sudo apt install -y gparted
sudo apt install -y menulibre
sudo apt install -y pavucontrol
sudo apt install -y psensor
sudo apt install -y pcmanfm
sudo apt install -y qbittorrent

# Big things that should be installed last.
sudo apt install -y steam-installer
sudo apt install -y wine

# Finish with updates, this time update certs too.
sudo update-ca-certificates -f
sudo apt update
sudo apt upgrade -y
sudo apt full-upgrade -y

echo
echo "Script has finished! You may wish to reboot your system now."
echo
