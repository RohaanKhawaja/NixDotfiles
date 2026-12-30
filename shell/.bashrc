# Enable starship
eval "$(starship init bash)"

# Enable fzf
eval "$(fzf --bash)"

# Set default editor to nvim
export EDITOR="nvim"
export VISUAL="nvim"
export GIT_EDITOR="nvim"

# General terminal aliases
alias cls='clear'
alias f='z'
alias fp='z ..'
alias fb='z -'
alias ff='fastfetch'
alias fe='nautilus .'
alias bs='source ~/.bashrc'
alias history='bat ~/.bash_history | rg'
alias copyPath='pwd | wl-copy'
alias treeCopy='tree -a | wl-copy'
alias battery='echo "$(cat /sys/class/power_supply/BAT1/capacity)% - $(cat /sys/class/power_supply/BAT1/status)"'
alias discord='discordo'
alias dc='discordo'
alias qr='zbarcam /dev/video0'
alias freboot='sudo systemctl reboot --firmware-setup'

# Aliases for mounting/unmounting
alias usbMount='sudo mount /dev/sda1 /mnt/usb && echo USB MOUNTED!'
alias usbUnmount='sudo umount /dev/sda1 && echo USB UNMOUNTED!'
alias androidMount='jmtpfs /mnt/phone'
alias androidUnmount='sudo fusermount -uz /mnt/phone'

# Nix Related Aliases
alias nr='sudo nixos-rebuild switch'
alias nrr='sudo nixos-rebuild switch && sudo reboot'
alias nt='sudo nixos-rebuild test'
alias nu='sudo nix-channel --update'
alias nru='sudo nixos-rebuild switch --upgrade'
alias ns="nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history"
alias ni='nix-shell -p'
alias ng='sudo nix-env --list-generations --profile /nix/var/nix/profiles/system'
alias nc='sudo nix-collect-garbage'
alias ncd='sudo nix-collect-garbage -d'

# Git Related Aliases
alias gs='git status'
alias gf='git fetch'
alias ga='git add -A'
alias gc='git commit -m'
alias gm='git merge origin main'
alias gp='git pull'
alias gpr='git push -u origin main'

# Neovim Related Aliases/Functions
alias v='nvim .'
# Greps file names in directory before oepning in nvim
function vf() {
  local file
  file=$(find "${1:-.}" -type f | fzf --preview 'bat --color=always {}')
  [ -n "$file" ] && nvim "$file"
}
# Search file contents and open at the matching line
function vg() {
  local result
  result=$(rg --line-number --color=always "${1:-.}" | fzf --ansi --delimiter=: --preview 'bat --color=always --highlight-line {2} {1}' --preview-window 'right:60%:+{2}')
  [ -n "$result" ] && nvim "$(echo "$result" | cut -d: -f1)" +"$(echo "$result" | cut -d: -f2)"
}

# Concatenate config files in directory tree and copy to clipboard
catdir() {
  local dir="${1:-.}"
  local output=""
  while IFS= read -r -d '' file; do
    output+="=== $file ===\n"
    output+="$(cat "$file")\n\n"
  done < <(find "$dir" -type f \( \
    -name "*.nix" \
    -o -name "*.lua" \
    -o -name "*.toml" \
    -o -name "*.kdl" \
    -o -name "*.kbd" \
    -o -name "*.json" \
    -o -name "*.yaml" \
    -o -name "*.yml" \
    -o -name "*.sh" \
    -o -name "*.bash" \
    -o -name "*.conf" \
    -o -name "*.ini" \
    -o -name "*.txt" \
    -o -name "*.md" \
  \) -print0)
  printf "%b" "$output" | wl-copy
  echo "Copied $(find "$dir" -type f \( -name "*.nix" -o -name "*.lua" -o -name "*.toml" -o -name "*.kdl" -o -name "*.kbd" -o -name "*.json" -o -name "*.yaml" -o -name "*.yml" -o -name "*.sh" -o -name "*.bash" -o -name "*.conf" -o -name "*.ini" -o -name "*.txt" -o -name "*.md" \) | wc -l) files to clipboard"
}

# Make folder then immediately cd into it
fdir() {
  mkdir -p "$1" && cd "$1"
}

function fimg() {
  local files imgs pdfs
  files=$(find "${1:-.}" -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
      -o -iname '*.gif' -o -iname '*.webp' -o -iname '*.svg' -o -iname '*.bmp' \
      -o -iname '*.tiff' -o -iname '*.avif' -o -iname '*.pdf' \) \
    | fzf -m --preview '
        case {} in
          *.[pP][dD][fF]) pdftoppm -png -singlefile -r 60 {} - | chafa -s ${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES} ;;
          *) chafa -s ${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES} {} ;;
        esac')
  [ -z "$files" ] && return

  imgs=$(printf '%s\n' "$files" | grep -iv '\.pdf$')
  pdfs=$(printf '%s\n' "$files" | grep -i '\.pdf$')

  [ -n "$imgs" ] && printf '%s\n' "$imgs" | xargs -d '\n' imv
  [ -n "$pdfs" ] && printf '%s\n' "$pdfs" | xargs -d '\n' -n1 tdf
}

# Org quick access
alias oi="nvim /mnt/shared/Documents/org/inbox.org"
alias ot="nvim /mnt/shared/Documents/org/tasks.org"
alias oj="nvim /mnt/shared/Documents/org/journal.org"
alias on="nvim /mnt/shared/Documents/org/notes/"
alias org="nvim /mnt/shared/Documents/org/"
alias todo='bat /mnt/shared/Documents/org/tasks.org'

# FZF Colour Scheme
export FZF_DEFAULT_OPTS='--color=fg:#f8f8f2,bg:#282a36,hl:#bd93f9 --color=fg+:#f8f8f2,bg+:#44475a,hl+:#bd93f9 --color=info:#ffb86c,prompt:#50fa7b,pointer:#ff79c6 --color=marker:#ff79c6,spinner:#ffb86c,header:#6272a4'

# Enable zoxide (keep at bottom of config)
eval "$(zoxide init bash)"
