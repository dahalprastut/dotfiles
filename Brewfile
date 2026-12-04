# Everything this Mac needs. Install it all with:  brew bundle --file=~/dotfiles/Brewfile
# Add a line here whenever you `brew install` something you want on every machine.

# --- Command-line tools ---
brew "git"
brew "gh"               # GitHub CLI (gh auth login)
brew "neovim"
brew "tmux"
brew "tree-sitter-cli"  # nvim-treesitter builds parsers with it
brew "ripgrep"          # telescope live grep
brew "fd"               # telescope file finder
brew "fzf"
brew "lazygit"
brew "jq"
brew "tree"
brew "wget"
brew "uv"               # Python

# --- Apps ---
# The `unless` guards skip apps that were installed by hand (drag-and-drop),
# so brew does not fail with "there is already an App at ...".
def app?(name) = File.exist?("/Applications/#{name}.app")

cask "ghostty"            unless app?("Ghostty")
cask "visual-studio-code" unless app?("Visual Studio Code")
cask "docker-desktop"     unless app?("Docker")
cask "slack"              unless app?("Slack")

# --- Fonts ---
cask "font-jetbrains-mono-nerd-font"  # icons for lualine, bufferline, neo-tree
