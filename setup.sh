#!/bin/bash
set -e

DOTFILES="$HOME/src/dotfiles"

# homebrew
if ! command -v brew >/dev/null; then
  echo "Installing Homebrew ..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(brew shellenv)"

# packages
echo "Installing brew packages ..."
brew bundle --file="$DOTFILES/Brewfile"

# runtimes
echo "Installing language runtimes via mise ..."
ln -sf "$DOTFILES/.mise.toml" ~/.mise.toml
eval "$(mise activate bash)"
mise install

# symlinks
echo "Linking config files ..."
ln -sf "$DOTFILES/.zshrc" ~/.zshrc
ln -sf "$DOTFILES/.gitconfig" ~/.gitconfig
ln -sf "$DOTFILES/.iex.exs" ~/.iex.exs
ln -sf "$DOTFILES/.gemrc" ~/.gemrc

mkdir -p ~/.config
ln -sf "$DOTFILES/starship.toml" ~/.config/starship.toml
ln -sf "$DOTFILES/.config/zed" ~/.config/zed
ln -sf "$DOTFILES/.config/gh" ~/.config/gh
ln -sf "$DOTFILES/.config/ghostty" ~/.config/ghostty
ln -sf "$DOTFILES/.config/mise" ~/.config/mise

mkdir -p ~/bin
for f in "$DOTFILES"/bin/*; do
  ln -sf "$f" ~/bin/
done

# elixir / phoenix
echo "Installing Hex and Phoenix ..."
mix local.hex --force
mix local.rebar --force
mix archive.install hex phx_new --force

# ruby
echo "Configuring Bundler ..."
gem update --system
bundle config --global jobs $(($(sysctl -n hw.ncpu) - 1))

# claude code
echo "Installing Claude Code ..."
npm install -g @anthropic-ai/claude-code

# github CLI auth
if ! gh auth status >/dev/null 2>&1; then
  echo ""
  echo "Run 'gh auth login' to authenticate with GitHub."
fi

echo ""
echo "Done. Open a new terminal to get started."
