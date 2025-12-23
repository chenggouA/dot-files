#!/bin/bash

# Dotfiles update script
# Pull latest changes from remote and sync to home directory

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the directory where this script is located
DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${BLUE}=== Updating Dotfiles ===${NC}"
echo ""

# Navigate to dotfiles directory
cd "$DOTFILES_DIR"

# Pull latest changes from remote
echo -e "${BLUE}[1/3] Pulling latest changes from remote...${NC}"
if git pull origin main 2>/dev/null || git pull origin master 2>/dev/null; then
    echo -e "${GREEN}✓ Repository updated${NC}"
else
    echo -e "${YELLOW}! Could not pull from remote (this is OK if you just cloned)${NC}"
fi
echo ""

# Update submodules to latest versions
echo -e "${BLUE}[2/3] Updating plugins to latest versions...${NC}"
git submodule update --init --recursive --remote
echo -e "${GREEN}✓ All plugins updated${NC}"
echo ""

# Sync to home directory
echo -e "${BLUE}[3/3] Syncing to home directory...${NC}"

# Backup and sync .zshrc
if [ -f "$DOTFILES_DIR/.zshrc" ]; then
    if [ -f "$HOME/.zshrc" ] && ! diff -q "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc" > /dev/null 2>&1; then
        backup="$HOME/.zshrc.backup.$(date +%Y%m%d_%H%M%S)"
        cp "$HOME/.zshrc" "$backup"
        echo -e "${YELLOW}  Backed up existing .zshrc to $backup${NC}"
    fi
    cp "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
    echo -e "${GREEN}✓ Synced .zshrc${NC}"
fi

# Backup and sync .p10k.zsh
if [ -f "$DOTFILES_DIR/.p10k.zsh" ]; then
    if [ -f "$HOME/.p10k.zsh" ] && ! diff -q "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh" > /dev/null 2>&1; then
        backup="$HOME/.p10k.zsh.backup.$(date +%Y%m%d_%H%M%S)"
        cp "$HOME/.p10k.zsh" "$backup"
        echo -e "${YELLOW}  Backed up existing .p10k.zsh to $backup${NC}"
    fi
    cp "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh"
    echo -e "${GREEN}✓ Synced .p10k.zsh${NC}"
fi

# Update plugin symlinks in Oh My Zsh
if [ -d "$HOME/.oh-my-zsh" ]; then
    mkdir -p "$HOME/.oh-my-zsh/custom/plugins"
    mkdir -p "$HOME/.oh-my-zsh/custom/themes"

    # Update plugin symlinks
    for plugin in "$DOTFILES_DIR/custom/plugins"/*; do
        if [ -d "$plugin" ] && [ "$(basename "$plugin")" != "example" ]; then
            plugin_name=$(basename "$plugin")
            target="$HOME/.oh-my-zsh/custom/plugins/$plugin_name"

            if [ -e "$target" ] && [ ! -L "$target" ]; then
                rm -rf "$target"
            fi

            if [ ! -e "$target" ]; then
                ln -s "$plugin" "$target"
            fi
        fi
    done
    echo -e "${GREEN}✓ Updated plugin symlinks${NC}"

    # Update theme symlink
    if [ -d "$DOTFILES_DIR/custom/themes/powerlevel10k" ]; then
        target="$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
        if [ -e "$target" ] && [ ! -L "$target" ]; then
            rm -rf "$target"
        fi
        if [ ! -e "$target" ]; then
            ln -s "$DOTFILES_DIR/custom/themes/powerlevel10k" "$target"
        fi
        echo -e "${GREEN}✓ Updated powerlevel10k theme${NC}"
    fi
fi

# Update Neovim config symlink
if [ -d "$DOTFILES_DIR/nvim" ]; then
    mkdir -p "$HOME/.config"
    nvim_target="$HOME/.config/nvim"
    if [ -e "$nvim_target" ] && [ ! -L "$nvim_target" ]; then
        backup="$HOME/.config/nvim.backup.$(date +%Y%m%d_%H%M%S)"
        mv "$nvim_target" "$backup"
        echo -e "${YELLOW}  Backed up existing nvim config to $backup${NC}"
    fi
    if [ ! -e "$nvim_target" ]; then
        ln -s "$DOTFILES_DIR/nvim" "$nvim_target"
    fi
    echo -e "${GREEN}✓ Updated Neovim config${NC}"
fi

echo ""
echo -e "${GREEN}=== Update Complete! ===${NC}"
echo ""
echo -e "${YELLOW}Next step:${NC}"
echo "  source ~/.zshrc  # Reload your shell configuration"
echo ""
