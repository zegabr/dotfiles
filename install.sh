#!/usr/bin/env bash
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  set -euo pipefail
fi

# define a list of directories to be stowed
directories=(nvim bash terminal)

# stow macOS-specific additions only when running on macOS
if [[ "${OSTYPE:-}" == "darwin"* ]]; then
  directories+=(macos)
fi

# stow Omarchy-specific additions only when running on Omarchy Linux
if [[ -d /usr/share/omarchy ]] || command -v omarchy >/dev/null 2>&1; then
  directories+=(omarchy)
fi

# iterate over the list of directories
for dir in "${directories[@]}"; do
  # un-stow the directory
  stow -D --verbose=2 "$dir"
  # stow the directory in the home directory
  stow --verbose=2 -t ~ "$dir"
done

if [ -f ~/.bashrc ]; then
  source ~/.bashrc
fi
