#!/bin/bash

# Dotfiles installation script
# This script pulls all submodules and syncs dotfiles to home directory

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get the directory where this script is located
DOTFILES_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${GREEN}=== Dotfiles Installation ===${NC}"
echo -e "${YELLOW}Dotfiles directory: ${DOTFILES_DIR}${NC}"

# Function to print status
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Update git repository
echo ""
echo -e "${GREEN}Step 1: Updating dotfiles repository${NC}"
cd "$DOTFILES_DIR"
if git pull origin main 2>/dev/null || git pull origin master 2>/dev/null; then
    print_status "Repository updated"
else
    print_warning "Could not pull from remote (this is OK if you just cloned)"
fi

# Initialize and update submodules
echo ""
echo -e "${GREEN}Step 2: Initializing and updating submodules${NC}"
git submodule init
git submodule update --recursive --remote
print_status "Submodules updated"

# Create necessary directories in home
echo ""
echo -e "${GREEN}Step 3: Creating necessary directories${NC}"
mkdir -p "$HOME/.config"
print_status "Created ~/.config directory"

# Backup existing files
backup_file() {
    local file="$1"
    if [ -e "$file" ] && [ ! -L "$file" ]; then
        local backup="${file}.backup.$(date +%Y%m%d_%H%M%S)"
        mv "$file" "$backup"
        print_warning "Backed up existing $file to $backup"
    fi
}

# Install Oh My Zsh if not present or incomplete
echo ""
echo -e "${GREEN}Step 4: Checking Oh My Zsh installation${NC}"
if [ ! -d "$HOME/.oh-my-zsh" ] || [ ! -f "$HOME/.oh-my-zsh/oh-my-zsh.sh" ]; then
    print_warning "Oh My Zsh not found. Installing..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    print_status "Oh My Zsh installed"
else
    print_status "Oh My Zsh already installed"
fi

# Ensure default shell is zsh
echo ""
echo -e "${GREEN}Step 4.5: Ensuring default shell is zsh${NC}"
if [ -n "$SHELL" ] && [ "$(basename "$SHELL")" != "zsh" ]; then
    if command -v zsh >/dev/null 2>&1; then
        if chsh -s "$(command -v zsh)"; then
            print_status "Default shell changed to zsh"
        else
            print_warning "Could not change default shell to zsh (permission required)"
        fi
    else
        print_warning "zsh not found. Please install zsh first"
    fi
else
    print_status "Default shell already set to zsh"
fi

# Sync zsh configuration
echo ""
echo -e "${GREEN}Step 5: Syncing zsh configuration${NC}"
backup_file "$HOME/.zshrc"
cp "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
print_status "Synced .zshrc"

# Sync Oh My Zsh custom directory
echo ""
echo -e "${GREEN}Step 6: Syncing Oh My Zsh custom plugins and themes${NC}"

# Create custom directories if they don't exist
mkdir -p "$HOME/.oh-my-zsh/custom/plugins"
mkdir -p "$HOME/.oh-my-zsh/custom/themes"

# Sync plugins
for plugin in "$DOTFILES_DIR/custom/plugins"/*; do
    if [ -d "$plugin" ] && [ "$(basename "$plugin")" != "example" ]; then
        plugin_name=$(basename "$plugin")
        target="$HOME/.oh-my-zsh/custom/plugins/$plugin_name"

        # Remove existing plugin if it exists
        if [ -e "$target" ]; then
            rm -rf "$target"
        fi

        # Create symlink
        ln -s "$plugin" "$target"
        print_status "Linked plugin: $plugin_name"
    fi
done

# Sync powerlevel10k theme
if [ -d "$DOTFILES_DIR/custom/themes/powerlevel10k" ]; then
    target="$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
    if [ -e "$target" ]; then
        rm -rf "$target"
    fi
    ln -s "$DOTFILES_DIR/custom/themes/powerlevel10k" "$target"
    print_status "Linked theme: powerlevel10k"
fi

# Sync example custom files if they exist
if [ -f "$DOTFILES_DIR/custom/example.zsh" ]; then
    cp "$DOTFILES_DIR/custom/example.zsh" "$HOME/.oh-my-zsh/custom/"
    print_status "Synced custom/example.zsh"
fi

# Sync Neovim configuration
echo ""
echo -e "${GREEN}Step 7: Syncing Neovim configuration${NC}"
if [ -d "$DOTFILES_DIR/nvim" ]; then
    nvim_target="$HOME/.config/nvim"
    backup_file "$nvim_target"

    # Remove existing nvim config if it exists
    if [ -e "$nvim_target" ]; then
        rm -rf "$nvim_target"
    fi

    # Create symlink
    ln -s "$DOTFILES_DIR/nvim" "$nvim_target"
    print_status "Linked Neovim configuration"
else
    print_warning "Neovim configuration not found in dotfiles"
fi

# Sync p10k configuration
echo ""
echo -e "${GREEN}Step 8: Syncing p10k configuration${NC}"
if [ -f "$DOTFILES_DIR/.p10k.zsh" ]; then
    backup_file "$HOME/.p10k.zsh"
    cp "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh"
    print_status "Synced p10k configuration"
else
    if [ -f "$HOME/.p10k.zsh" ]; then
        print_status "p10k configuration already exists at ~/.p10k.zsh"
    else
        print_warning "p10k configuration not found. Run 'p10k configure' to set it up"
    fi
fi

# Final message
echo ""
echo -e "${GREEN}=== Installation Complete! ===${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Restart your terminal or run: source ~/.zshrc"
echo "2. Your p10k theme configuration has been synced automatically!"
echo "3. (Optional) Run 'p10k configure' if you want to customize the theme"
echo ""
echo -e "${GREEN}To update in the future, simply run this script again!${NC}"
