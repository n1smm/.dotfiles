export PATH="/home/thiew/.local/bin:$PATH"
export PATH="/home/thiew/.local/share/yabridge:$PATH"
export PATH="/home/thiew/.platformio/penv/bin:$PATH"
export PATH="/home/thiew/.cabal/bin:$PATH"
export PATH="/home/thiew/git_apps/emsdk:$PATH"
export PATH="/home/thiew/git_apps/emsdk/upstream/emscripten:$PATH"
export PATH="$PATH:/home/thiew/.foundry/bin"
export PG_OF_PATH="/home/thiew/git_apps/openFrameworks_gcc6_64"
export PATH="/opt/nvim-linux-x86_64/bin:$PATH"
export PATH=$HOME/.local/state/nix/profiles/per-user/thiew/profile/bin:$PATH
export NIX_CONF_DIR=$HOME/.config/nix
export EDITOR="nvim"

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="xiong-chiamiov-plus"

plugins=( 
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
	git-prompt
)

source $ZSH/oh-my-zsh.sh

# clear puts pokemon on top, for normal clear do clearall
clearall() {
  clear
}
alias clear="clearall && pokemon-colorscripts --no-title -s -r"

#full valgrind flags
alias valfull="valgrind --leak-check=full --track-origins=yes --show-leak-kinds=all --track-fds=yes -s"

#python
alias py="python"
#android-studio
alias android="~/.local/android-studio/bin/studio.sh"

alias pdf="xdg-open"

#check directory disk usage
alias dir_space="du -h . -d 1 | sort -rh"

#wallpaper wall-norm is animated wall-save is non animated one
alias wall-norm="$HOME/.scripts/background_changer.sh norm"
alias wall-save="$HOME/.scripts/background_changer.sh save"
alias wall-variant="$HOME/.scripts/background_changer.sh variant"

#changing light/dark theme
alias light="kitten themes light-theme"
alias dark="kitten themes dark-theme"
alias aqua="kitten themes aquarium-theme"

#unbind A-a for use as tmux prefix
bindkey -r "^[a"


#projucer
alias projucer="/home/thiew/git_apps/juce/extras/Projucer/Builds/LinuxMakefile/build/Projucer"
alias projucer-host="/home/thiew/git_apps/juce/extras/AudioPluginHost/Builds/LinuxMakefile/build/AudioPluginHost"
#nvim source
alias nvimSource="source ~/.config/nvim/lua/nism/init.lua"

#Godot
# alias godot="/home/thiew/git_apps/godot/Godot_v4.5.1-stable_linux.x86_64"
alias godot="/home/thiew/git_apps/godot/Godot_v4.6-stable_linux.x86_64"

#c/cpp templates
alias cpp_template="/home/thiew/.scripts/create_cpp_template_dir.sh"
alias cpp_class="/home/thiew/.scripts/create_cpp_class.sh"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Display Pokemon-colorscripts
# Project page: https://gitlab.com/phoneybadger/pokemon-colorscripts#on-other-distros-and-macos
pokemon-colorscripts --no-title -s -r

source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

fpath=(/home/thiew/.local/share/zsh-completion/completions $fpath) # avalanche completion
rm -f ~/.zcompdump; compinit # avalanche completion
export PATH=$HOME/.local/state/nix/profiles/per-user/thiew/profile/bin:$PATH

if [ -e /home/thiew/.nix-profile/etc/profile.d/nix.sh ]; then . /home/thiew/.nix-profile/etc/profile.d/nix.sh; fi # added by Nix installer
