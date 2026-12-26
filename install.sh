#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Catppuccin Mocha Dotfiles — Interactive All-in-One Installer
# Supports interactive multi-select TUI (Arrows/jk + Space + Number keys),
# automatic per-module dependency installation, backups, config deployment,
# and post-install setup (vim-plug + plugins, fc-cache, Fisher).
# ==============================================================================

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/config"
DEST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$DEST_DIR/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

MODE="copy"          # Default: copy config contents (override with --symlink)
INSTALL_DEPS=1       # Default: install dependencies automatically
DEPS_ONLY=0
DRY_RUN=0
AUTO_YES=0
SELECT_ALL=0
MODULES=()

# Ordered module catalog
ALL_MODULES=(
  kitty
  fish
  fastfetch
  vim
  yazi
  rmpc
  zed
  fontconfig
  gtk-3.0
  gtk-4.0
  environment.d
)

declare -A MODULE_DESC=(
  [kitty]="Kitty terminal + 15 unified themes, RGB previewer & kittens"
  [fish]="Fish shell + Catppuccin prompt, fftheme/kttheme & RTL helpers"
  [fastfetch]="Modular Fastfetch engine (26 themes, 12 layouts, 30 Braille logos)"
  [vim]="Vim 9.2 C/C++/Qt6/QML IDE + vim-plug (21 plugins) & Makefile snippets"
  [yazi]="Yazi file manager + native Catppuccin Mocha theme & keymap"
  [rmpc]="rmpc MPD music player + Catppuccin Mocha theme"
  [zed]="Zed editor dark theme (Tailwind Syntax) & JetBrains keymap"
  [fontconfig]="System font fallback (Noto Sans -> Vazirmatn -> CJK -> Emoji)"
  [gtk-3.0]="GTK 3 dark theme (Adwaita-dark + Papirus-Dark icons)"
  [gtk-4.0]="GTK 4 dark theme (Adwaita-dark + Papirus-Dark icons)"
  [environment.d]="Qt -> GTK3 dark theme environment integration"
)

# ------------------------------------------------------------------------------
# Catppuccin Mocha ANSI Colors
# ------------------------------------------------------------------------------
if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_MAUVE=$'\033[38;2;203;166;247m'
  C_BLUE=$'\033[38;2;137;180;250m'
  C_TEAL=$'\033[38;2;148;226;213m'
  C_GREEN=$'\033[38;2;166;227;161m'
  C_YELLOW=$'\033[38;2;249;226;175m'
  C_RED=$'\033[38;2;243;139;168m'
  C_PINK=$'\033[38;2;245;194;231m'
  C_TEXT=$'\033[38;2;205;214;244m'
  C_SUBTEXT=$'\033[38;2;166;173;200m'
  C_OVERLAY=$'\033[38;2;108;112;134m'
  C_BG_SEL=$'\033[48;2;49;50;68m'
else
  C_RESET="" C_BOLD="" C_DIM="" C_MAUVE="" C_BLUE="" C_TEAL=""
  C_GREEN="" C_YELLOW="" C_RED="" C_PINK="" C_TEXT="" C_SUBTEXT=""
  C_OVERLAY="" C_BG_SEL=""
fi

info()    { printf "%b▸%b %s\n" "$C_BLUE" "$C_RESET" "$*"; }
success() { printf "%b✓%b %s\n" "$C_GREEN" "$C_RESET" "$*"; }
warn()    { printf "%b!%b %s\n" "$C_YELLOW" "$C_RESET" "$*"; }
err()     { printf "%b✘%b %s\n" "$C_RED" "$C_RESET" "$*" >&2; }
section() { printf "\n%b%b━━ %s ━━%b\n" "$C_BOLD" "$C_MAUVE" "$*" "$C_RESET"; }

# ------------------------------------------------------------------------------
# Usage & CLI Parsing
# ------------------------------------------------------------------------------
usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS] [module ...]

Interactive all-in-one installer for Catppuccin Mocha Dotfiles.
Running without module arguments opens the interactive multi-select menu.

Options:
  --all         Select and install all modules non-interactively
  --copy        Copy config files into place (default)
  --symlink     Symlink config files instead of copying
  --no-deps     Skip automatic package/dependency installation
  --deps-only   Install dependencies only (do not copy/link configs)
  --dry-run     Preview actions without modifying anything
  -y, --yes     Non-interactive mode (auto-confirm package manager prompts)
  -h, --help    Show this help message

Available modules:
EOF
  local i=1
  for mod in "${ALL_MODULES[@]}"; do
    printf "  %2d. %-14s %s\n" "$i" "$mod" "${MODULE_DESC[$mod]}"
    i=$((i + 1))
  done
  cat <<EOF

Examples:
  ./install.sh                         # Launch interactive selector menu
  ./install.sh kitty fish vim          # Install Kitty, Fish & Vim (deps + configs)
  ./install.sh --all -y                # Install everything automatically
  ./install.sh --symlink --no-deps vim # Symlink Vim configs only
EOF
}

is_valid_module() {
  local needle="$1"
  for m in "${ALL_MODULES[@]}"; do
    [[ "$m" == "$needle" ]] && return 0
  done
  return 1
}

for arg in "$@"; do
  case "$arg" in
    --all)       SELECT_ALL=1 ;;
    --copy)      MODE="copy" ;;
    --symlink)   MODE="symlink" ;;
    --no-deps)   INSTALL_DEPS=0 ;;
    --deps-only) DEPS_ONLY=1 ;;
    --dry-run)   DRY_RUN=1 ;;
    -y|--yes)    AUTO_YES=1 ;;
    -h|--help)   usage; exit 0 ;;
    -*)
      err "Unknown option: $arg"
      echo "Run '$(basename "$0") --help' for usage." >&2
      exit 1
      ;;
    *)
      if ! is_valid_module "$arg"; then
        err "Unknown module: $arg"
        echo "Available modules: ${ALL_MODULES[*]}" >&2
        exit 1
      fi
      MODULES+=("$arg")
      ;;
  esac
done

# ------------------------------------------------------------------------------
# Interactive Multi-Select TUI
# Navigation: Up/Down or j/k | Toggle: Space or 1-11 | n: enter numbers |
#             a: all/none | m: copy/symlink | d: deps on/off | Enter: install
# ------------------------------------------------------------------------------
CURSOR_HIDDEN=0
restore_terminal() {
  if [[ "$CURSOR_HIDDEN" -eq 1 ]]; then
    printf '\033[?25h'
    CURSOR_HIDDEN=0
  fi
}
trap restore_terminal EXIT INT TERM

toggle_by_number() {
  local num="$1"
  local count="${#ALL_MODULES[@]}"
  if [[ "$num" =~ ^[0-9]+$ ]] && (( num >= 1 && num <= count )); then
    local idx=$((num - 1))
    SELECTED[$idx]=$(( 1 - SELECTED[$idx] ))
    CURSOR=$idx
    return 0
  fi
  return 1
}

apply_number_expression() {
  local expr="$1"
  local count="${#ALL_MODULES[@]}"
  expr="${expr//,/ }"
  if [[ "$expr" == "all" || "$expr" == "*" ]]; then
    for ((i = 0; i < count; i++)); do SELECTED[$i]=1; done
    return 0
  elif [[ "$expr" == "none" || "$expr" == "0" ]]; then
    for ((i = 0; i < count; i++)); do SELECTED[$i]=0; done
    return 0
  fi
  local token start end n
  for token in $expr; do
    if [[ "$token" =~ ^([0-9]+)-([0-9]+)$ ]]; then
      start="${BASH_REMATCH[1]}"
      end="${BASH_REMATCH[2]}"
      if (( start <= end )); then
        for ((n = start; n <= end; n++)); do
          toggle_by_number "$n" || true
        done
      fi
    elif [[ "$token" =~ ^[0-9]+$ ]]; then
      toggle_by_number "$token" || true
    fi
  done
}

run_interactive_menu() {
  local count="${#ALL_MODULES[@]}"
  local i
  SELECTED=()
  for ((i = 0; i < count; i++)); do
    SELECTED[$i]=0
  done

  CURSOR=0
  local status_msg=""
  local drawn_lines=0

  printf '\033[?25l'
  CURSOR_HIDDEN=1

  render_menu() {
    if (( drawn_lines > 0 )); then
      printf '\033[%dA' "$drawn_lines"
    fi

    local lines=0
    local sel_count=0
    for ((i = 0; i < count; i++)); do
      sel_count=$((sel_count + SELECTED[i]))
    done

    local deps_label
    if [[ "$INSTALL_DEPS" -eq 1 ]]; then
      deps_label="${C_GREEN}ON${C_RESET}"
    else
      deps_label="${C_RED}OFF${C_RESET}"
    fi

    printf "\033[K%b%b╭──────────────────────────────────────────────────────────────────────────────╮%b\n" "$C_BOLD" "$C_MAUVE" "$C_RESET"; lines=$((lines + 1))
    printf "\033[K%b%b│%b  %b🌙 Catppuccin Mocha Dotfiles — Interactive Installer%b                        %b│%b\n" "$C_BOLD" "$C_MAUVE" "$C_RESET" "$C_BOLD$C_PINK" "$C_RESET" "$C_BOLD$C_MAUVE" "$C_RESET"; lines=$((lines + 1))
    printf "\033[K%b%b╰──────────────────────────────────────────────────────────────────────────────╯%b\n" "$C_BOLD" "$C_MAUVE" "$C_RESET"; lines=$((lines + 1))
    printf "\033[K  %bMode:%b %b%-7s%b  %b│%b  %bAuto-Deps:%b %b  %b│%b  %bSelected:%b %b%d/%d%b\n" \
      "$C_SUBTEXT" "$C_RESET" "$C_TEAL$C_BOLD" "$MODE" "$C_RESET" \
      "$C_OVERLAY" "$C_RESET" \
      "$C_SUBTEXT" "$C_RESET" "$deps_label" \
      "$C_OVERLAY" "$C_RESET" \
      "$C_SUBTEXT" "$C_RESET" "$C_GREEN$C_BOLD" "$sel_count" "$count" "$C_RESET"; lines=$((lines + 1))
    printf "\033[K\n"; lines=$((lines + 1))

    local term_cols
    term_cols="$(tput cols 2>/dev/null || echo "${COLUMNS:-80}")"
    local max_desc=$(( term_cols - 28 ))
    if (( max_desc < 16 )); then max_desc=16; fi

    local mod desc short_desc num checkbox pointer row_prefix row_suffix
    for ((i = 0; i < count; i++)); do
      mod="${ALL_MODULES[$i]}"
      desc="${MODULE_DESC[$mod]}"
      if (( ${#desc} > max_desc )); then
        short_desc="${desc:0:$((max_desc - 1))}…"
      else
        short_desc="$desc"
      fi
      num=$((i + 1))

      if [[ "${SELECTED[$i]}" -eq 1 ]]; then
        checkbox="${C_GREEN}${C_BOLD}[✓]${C_RESET}"
      else
        checkbox="${C_OVERLAY}[ ]${C_RESET}"
      fi

      if [[ "$i" -eq "$CURSOR" ]]; then
        pointer="${C_MAUVE}${C_BOLD}❯${C_RESET}"
        row_prefix="${C_BG_SEL}"
        row_suffix="${C_RESET}"
        printf "\033[K %b %b %b%b%2d.%b %b%b%-14s%b %b%s%b%b\n" \
          "$pointer" "$checkbox" "$row_prefix" "$C_YELLOW$C_BOLD" "$num" "$C_RESET" \
          "$row_prefix" "$C_BOLD$C_TEXT" "$mod" "$C_RESET" \
          "$row_prefix$C_SUBTEXT" "$short_desc" "$row_suffix" "$C_RESET"
      else
        pointer=" "
        printf "\033[K %b %b %b%2d.%b %b%-14s%b %b%s%b\n" \
          "$pointer" "$checkbox" "$C_OVERLAY" "$num" "$C_RESET" \
          "$C_TEXT" "$mod" "$C_RESET" \
          "$C_OVERLAY" "$short_desc" "$C_RESET"
      fi
      lines=$((lines + 1))
    done

    printf "\033[K\n"; lines=$((lines + 1))
    printf "\033[K  %bControls:%b %b↑/↓%b or %bj/k%b Navigate  %b│%b  %bSpace%b or %b1-%d%b Toggle  %b│%b  %bn%b Type numbers\n" \
      "$C_BOLD$C_BLUE" "$C_RESET" "$C_TEAL" "$C_RESET" "$C_TEAL" "$C_RESET" "$C_OVERLAY" "$C_RESET" \
      "$C_TEAL" "$C_RESET" "$C_TEAL" "$count" "$C_RESET" "$C_OVERLAY" "$C_RESET" "$C_TEAL" "$C_RESET"; lines=$((lines + 1))
    printf "\033[K            %ba%b All/None  %b│%b  %bm%b Copy/Symlink  %b│%b  %bd%b Deps on/off  %b│%b  %bEnter%b Install  %b│%b  %bq%b Quit\n" \
      "$C_TEAL" "$C_RESET" "$C_OVERLAY" "$C_RESET" "$C_TEAL" "$C_RESET" "$C_OVERLAY" "$C_RESET" \
      "$C_TEAL" "$C_RESET" "$C_OVERLAY" "$C_RESET" "$C_GREEN$C_BOLD" "$C_RESET" "$C_OVERLAY" "$C_RESET" "$C_RED" "$C_RESET"; lines=$((lines + 1))

    if [[ -n "$status_msg" ]]; then
      printf "\033[K  %b%s%b\n" "$C_YELLOW" "$status_msg" "$C_RESET"
    else
      printf "\033[K\n"
    fi
    lines=$((lines + 1))

    drawn_lines=$lines
  }

  local key next1 next2 pending_key=""
  while true; do
    render_menu
    status_msg=""

    if [[ -n "$pending_key" ]]; then
      key="$pending_key"
      pending_key=""
    else
      IFS= read -rsn1 key </dev/tty || break
    fi

    # Handle Escape sequences (Arrow keys) or standalone Esc
    if [[ "$key" == $'\x1b' ]]; then
      if IFS= read -rsn1 -t 0.05 next1 </dev/tty; then
        if [[ "$next1" == "[" || "$next1" == "O" ]]; then
          if IFS= read -rsn1 -t 0.05 next2 </dev/tty; then
            case "$next2" in
              A) CURSOR=$(( (CURSOR - 1 + count) % count )) ;;
              B) CURSOR=$(( (CURSOR + 1) % count )) ;;
            esac
          fi
        fi
      else
        restore_terminal
        echo ""
        warn "Installation cancelled."
        exit 0
      fi
      continue
    fi

    case "$key" in
      "") # Enter
        MODULES=()
        for ((i = 0; i < count; i++)); do
          if [[ "${SELECTED[$i]}" -eq 1 ]]; then
            MODULES+=("${ALL_MODULES[$i]}")
          fi
        done
        if [[ ${#MODULES[@]} -eq 0 ]]; then
          status_msg="Please select at least one option (Space, number key, or 'a' for all)."
          continue
        fi
        restore_terminal
        return 0
        ;;
      " ") # Space toggles current item
        SELECTED[$CURSOR]=$(( 1 - SELECTED[$CURSOR] ))
        ;;
      k|K)
        CURSOR=$(( (CURSOR - 1 + count) % count ))
        ;;
      j|J)
        CURSOR=$(( (CURSOR + 1) % count ))
        ;;
      a|A)
        local all_on=1
        for ((i = 0; i < count; i++)); do
          [[ "${SELECTED[$i]}" -eq 0 ]] && { all_on=0; break; }
        done
        local target=$(( 1 - all_on ))
        for ((i = 0; i < count; i++)); do
          SELECTED[$i]=$target
        done
        ;;
      m|M)
        if [[ "$MODE" == "copy" ]]; then
          MODE="symlink"
        else
          MODE="copy"
        fi
        ;;
      d|D)
        INSTALL_DEPS=$(( 1 - INSTALL_DEPS ))
        ;;
      n|N)
        restore_terminal
        printf "\033[1A\033[K  %bEnter numbers (e.g. 1 3 4 or 1-5 or all):%b " "$C_MAUVE$C_BOLD" "$C_RESET"
        local num_input=""
        IFS= read -r num_input </dev/tty || true
        apply_number_expression "$num_input"
        printf '\033[?25l'
        CURSOR_HIDDEN=1
        ;;
      q|Q)
        restore_terminal
        echo ""
        warn "Installation cancelled."
        exit 0
        ;;
      [1-9])
        # Support 2-digit numbers (10, 11) with a brief 0.35s chord window on '1'
        if (( count >= 10 && key * 10 <= count )); then
          local second=""
          if IFS= read -rsn1 -t 0.35 second </dev/tty; then
            if [[ "$second" =~ ^[0-9]$ ]] && (( key * 10 + second <= count )); then
              toggle_by_number "$(( key * 10 + second ))"
            else
              toggle_by_number "$key"
              pending_key="$second"
            fi
          else
            toggle_by_number "$key"
          fi
        else
          toggle_by_number "$key"
        fi
        ;;
    esac
  done
}

# ------------------------------------------------------------------------------
# Package Manager Detection & Dependency Mapping
# ------------------------------------------------------------------------------
PKG_MGR="unknown"
AUR_HELPER=""
SUDO_CMD=()

detect_package_manager() {
  if command -v pacman >/dev/null 2>&1; then
    PKG_MGR="pacman"
    if command -v paru >/dev/null 2>&1; then
      AUR_HELPER="paru"
    elif command -v yay >/dev/null 2>&1; then
      AUR_HELPER="yay"
    fi
  elif command -v apt-get >/dev/null 2>&1; then
    PKG_MGR="apt"
  elif command -v dnf >/dev/null 2>&1; then
    PKG_MGR="dnf"
  elif command -v zypper >/dev/null 2>&1; then
    PKG_MGR="zypper"
  else
    PKG_MGR="unknown"
  fi

  if [[ "$EUID" -ne 0 ]] && command -v sudo >/dev/null 2>&1; then
    SUDO_CMD=(sudo)
  fi
}

is_pkg_installed() {
  local pkg="$1"
  case "$PKG_MGR" in
    pacman) pacman -Q "$pkg" >/dev/null 2>&1 ;;
    apt)    dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" ;;
    dnf)    rpm -q "$pkg" >/dev/null 2>&1 ;;
    zypper) rpm -q "$pkg" >/dev/null 2>&1 ;;
    *)      return 1 ;;
  esac
}

collect_module_deps() {
  local mod="$1"
  case "$PKG_MGR" in
    pacman)
      case "$mod" in
        kitty)         NATIVE_PKGS+=(kitty fzf python fontconfig ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols-mono); AUR_PKGS+=(vazirmatn-fonts) ;;
        fish)          NATIVE_PKGS+=(fish git curl fzf zoxide fribidi); AUR_PKGS+=(bicon-git) ;;
        fastfetch)     NATIVE_PKGS+=(fastfetch python fzf) ;;
        vim)           NATIVE_PKGS+=(vim git curl ripgrep fzf ctags xclip clang gcc gdb cmake ninja make) ;;
        yazi)          NATIVE_PKGS+=(yazi ffmpeg 7zip jq poppler fd ripgrep fzf zoxide imagemagick) ;;
        rmpc)          NATIVE_PKGS+=(rmpc mpd) ;;
        zed)           NATIVE_PKGS+=(zed) ;;
        fontconfig)    NATIVE_PKGS+=(fontconfig noto-fonts noto-fonts-cjk noto-fonts-emoji); AUR_PKGS+=(vazirmatn-fonts) ;;
        gtk-3.0)       NATIVE_PKGS+=(gtk3 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        gtk-4.0)       NATIVE_PKGS+=(gtk4 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        environment.d) NATIVE_PKGS+=(gtk3) ;;
      esac
      ;;
    apt)
      case "$mod" in
        kitty)         NATIVE_PKGS+=(kitty fzf python3 fontconfig fonts-vazirmatn) ;;
        fish)          NATIVE_PKGS+=(fish git curl fzf zoxide libfribidi-bin) ;;
        fastfetch)     NATIVE_PKGS+=(fastfetch python3 fzf) ;;
        vim)           NATIVE_PKGS+=(vim-gtk3 git curl ripgrep fzf universal-ctags xclip clangd clang-format g++ gdb cmake ninja-build make) ;;
        yazi)          NATIVE_PKGS+=(ffmpeg 7zip jq poppler-utils fd-find ripgrep fzf zoxide imagemagick) ;;
        rmpc)          NATIVE_PKGS+=(mpd) ;;
        zed)           NATIVE_PKGS+=(curl) ;;
        fontconfig)    NATIVE_PKGS+=(fontconfig fonts-noto fonts-noto-cjk fonts-noto-color-emoji fonts-vazirmatn) ;;
        gtk-3.0)       NATIVE_PKGS+=(libgtk-3-0 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        gtk-4.0)       NATIVE_PKGS+=(libgtk-4-1 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        environment.d) NATIVE_PKGS+=(libgtk-3-0) ;;
      esac
      ;;
    dnf)
      case "$mod" in
        kitty)         NATIVE_PKGS+=(kitty fzf python3 fontconfig) ;;
        fish)          NATIVE_PKGS+=(fish git curl fzf zoxide fribidi) ;;
        fastfetch)     NATIVE_PKGS+=(fastfetch python3 fzf) ;;
        vim)           NATIVE_PKGS+=(vim-enhanced git curl ripgrep fzf ctags xclip clang-tools-extra gcc-c++ gdb cmake ninja-build make) ;;
        yazi)          NATIVE_PKGS+=(yazi jq poppler-utils fd-find ripgrep fzf zoxide ImageMagick) ;;
        rmpc)          NATIVE_PKGS+=(mpd) ;;
        zed)           NATIVE_PKGS+=(curl) ;;
        fontconfig)    NATIVE_PKGS+=(fontconfig google-noto-sans-fonts google-noto-sans-cjk-fonts google-noto-emoji-color-fonts) ;;
        gtk-3.0)       NATIVE_PKGS+=(gtk3 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        gtk-4.0)       NATIVE_PKGS+=(gtk4 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        environment.d) NATIVE_PKGS+=(gtk3) ;;
      esac
      ;;
    zypper)
      case "$mod" in
        kitty)         NATIVE_PKGS+=(kitty fzf python3 fontconfig) ;;
        fish)          NATIVE_PKGS+=(fish git curl fzf zoxide fribidi) ;;
        fastfetch)     NATIVE_PKGS+=(fastfetch python3 fzf) ;;
        vim)           NATIVE_PKGS+=(vim git curl ripgrep fzf ctags xclip clang gcc-c++ gdb cmake ninja make) ;;
        yazi)          NATIVE_PKGS+=(yazi ffmpeg 7zip jq poppler-tools fd ripgrep fzf zoxide ImageMagick) ;;
        rmpc)          NATIVE_PKGS+=(mpd) ;;
        zed)           NATIVE_PKGS+=(curl) ;;
        fontconfig)    NATIVE_PKGS+=(fontconfig noto-sans-fonts noto-coloremoji-fonts) ;;
        gtk-3.0)       NATIVE_PKGS+=(gtk3 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        gtk-4.0)       NATIVE_PKGS+=(gtk4 gnome-themes-extra papirus-icon-theme adwaita-icon-theme) ;;
        environment.d) NATIVE_PKGS+=(gtk3) ;;
      esac
      ;;
  esac
}

dedup_array() {
  local -n _arr="$1"
  local -A seen=()
  local out=()
  local item
  for item in "${_arr[@]+"${_arr[@]}"}"; do
    if [[ -n "$item" && -z "${seen[$item]+x}" ]]; then
      seen["$item"]=1
      out+=("$item")
    fi
  done
  _arr=("${out[@]+"${out[@]}"}")
}

install_dependencies() {
  detect_package_manager
  section "Installing Dependencies ($PKG_MGR)"

  if [[ "$PKG_MGR" == "unknown" ]]; then
    warn "No supported package manager detected (pacman, apt, dnf, zypper). Skipping package installation."
    return 0
  fi

  NATIVE_PKGS=()
  AUR_PKGS=()
  local mod
  for mod in "${MODULES[@]}"; do
    collect_module_deps "$mod"
  done

  dedup_array NATIVE_PKGS
  dedup_array AUR_PKGS

  local missing_native=()
  local pkg
  for pkg in "${NATIVE_PKGS[@]+"${NATIVE_PKGS[@]}"}"; do
    if ! is_pkg_installed "$pkg"; then
      missing_native+=("$pkg")
    fi
  done

  local missing_aur=()
  for pkg in "${AUR_PKGS[@]+"${AUR_PKGS[@]}"}"; do
    if ! is_pkg_installed "$pkg"; then
      missing_aur+=("$pkg")
    fi
  done

  if [[ ${#missing_native[@]} -eq 0 && ${#missing_aur[@]} -eq 0 ]]; then
    success "All dependencies for the selected modules are already installed!"
    return 0
  fi

  if [[ ${#missing_native[@]} -gt 0 ]]; then
    info "Packages to install (${#missing_native[@]}): ${missing_native[*]}"
    if [[ "$DRY_RUN" -eq 1 ]]; then
      info "[dry-run] Would install via $PKG_MGR: ${missing_native[*]}"
    else
      case "$PKG_MGR" in
        pacman)
          local flags=(--needed)
          [[ "$AUTO_YES" -eq 1 ]] && flags+=(--noconfirm)
          if ! "${SUDO_CMD[@]}" pacman -S "${flags[@]}" "${missing_native[@]}"; then
            warn "Batch pacman install hit an issue — retrying packages individually..."
            for pkg in "${missing_native[@]}"; do
              "${SUDO_CMD[@]}" pacman -S "${flags[@]}" "$pkg" || warn "Skipped unavailable package: $pkg"
            done
          fi
          ;;
        apt)
          "${SUDO_CMD[@]}" apt-get update -qq || true
          local flags=()
          [[ "$AUTO_YES" -eq 1 ]] && flags+=(-y)
          if ! "${SUDO_CMD[@]}" apt-get install "${flags[@]}" "${missing_native[@]}"; then
            warn "Batch apt install hit an issue — retrying packages individually..."
            for pkg in "${missing_native[@]}"; do
              "${SUDO_CMD[@]}" apt-get install "${flags[@]}" "$pkg" || warn "Skipped unavailable package: $pkg"
            done
          fi
          ;;
        dnf)
          local flags=()
          [[ "$AUTO_YES" -eq 1 ]] && flags+=(-y)
          if ! "${SUDO_CMD[@]}" dnf install "${flags[@]}" "${missing_native[@]}"; then
            warn "Batch dnf install hit an issue — retrying packages individually..."
            for pkg in "${missing_native[@]}"; do
              "${SUDO_CMD[@]}" dnf install "${flags[@]}" "$pkg" || warn "Skipped unavailable package: $pkg"
            done
          fi
          ;;
        zypper)
          local flags=()
          [[ "$AUTO_YES" -eq 1 ]] && flags+=(-y)
          if ! "${SUDO_CMD[@]}" zypper install "${flags[@]}" "${missing_native[@]}"; then
            warn "Batch zypper install hit an issue — retrying packages individually..."
            for pkg in "${missing_native[@]}"; do
              "${SUDO_CMD[@]}" zypper install "${flags[@]}" "$pkg" || warn "Skipped unavailable package: $pkg"
            done
          fi
          ;;
      esac
    fi
  fi

  # Optional AUR packages on Arch
  if [[ "$PKG_MGR" == "pacman" && ${#missing_aur[@]} -gt 0 ]]; then
    if [[ -n "$AUR_HELPER" ]]; then
      info "Optional AUR packages (${#missing_aur[@]}): ${missing_aur[*]}"
      if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[dry-run] Would install via $AUR_HELPER: ${missing_aur[*]}"
      else
        local aur_flags=(--needed)
        [[ "$AUTO_YES" -eq 1 ]] && aur_flags+=(--noconfirm)
        for pkg in "${missing_aur[@]}"; do
          "$AUR_HELPER" -S "${aur_flags[@]}" "$pkg" || warn "Optional AUR package skipped: $pkg"
        done
      fi
    else
      warn "Optional AUR packages not installed (no yay/paru found): ${missing_aur[*]}"
    fi
  fi

  # Install Zed via official script on non-Arch distros if requested and missing
  for mod in "${MODULES[@]}"; do
    if [[ "$mod" == "zed" && "$PKG_MGR" != "pacman" ]] && ! command -v zed >/dev/null 2>&1; then
      if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[dry-run] Would install Zed via official installer (https://zed.dev/install.sh)"
      elif command -v curl >/dev/null 2>&1; then
        info "Installing Zed editor via official installer..."
        curl -fsSL https://zed.dev/install.sh | sh || warn "Zed official installer failed — install manually from https://zed.dev"
      fi
    fi
  done
}

# ------------------------------------------------------------------------------
# Config Backup & Deployment
# ------------------------------------------------------------------------------
backup_if_exists() {
  local target="$1"
  local rel_backup="$2"
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      info "  [dry-run] Would back up $target -> $BACKUP_DIR/$rel_backup"
      return 0
    fi
    mkdir -p "$BACKUP_DIR/$(dirname "$rel_backup")"
    mv "$target" "$BACKUP_DIR/$rel_backup"
    printf "  %bBacked up%b %s -> %s\n" "$C_OVERLAY" "$C_RESET" "$target" "$BACKUP_DIR/$rel_backup"
  fi
}

deploy_path() {
  local src="$1"
  local dst="$2"
  local rel_backup="$3"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    info "  [dry-run] Would $MODE $src -> $dst"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"
  backup_if_exists "$dst" "$rel_backup"
  if [[ "$MODE" == "symlink" ]]; then
    ln -s "$src" "$dst"
  else
    cp -a "$src" "$dst"
  fi
}

install_vim_module() {
  local vim_src="$SRC_DIR/vim"
  info "Deploying vim ($MODE)..."

  # ~/.vimrc
  deploy_path "$vim_src/vimrc" "$HOME/.vimrc" "home/.vimrc"

  # ~/.vim/after/ftplugin/* (per-file to preserve undo/swap/plugged)
  if [[ -d "$vim_src/after" ]]; then
    while IFS= read -r -d '' file; do
      local rel="${file#"$vim_src"/}"
      deploy_path "$file" "$HOME/.vim/$rel" "home/.vim/$rel"
    done < <(find "$vim_src/after" -mindepth 1 \( -type f -o -type l \) -print0)
  fi

  # ~/.vsnip/* (custom Makefile snippets)
  if [[ -d "$vim_src/vsnip" ]]; then
    while IFS= read -r -d '' file; do
      local rel="${file#"$vim_src/vsnip"/}"
      deploy_path "$file" "$HOME/.vsnip/$rel" "home/.vsnip/$rel"
    done < <(find "$vim_src/vsnip" -mindepth 1 \( -type f -o -type l \) -print0)
  fi

  if [[ "$DRY_RUN" -eq 0 ]]; then
    mkdir -p "$HOME/.vim/undo" "$HOME/.vim/swap"
  fi
  success "vim configs deployed (~/.vimrc, ~/.vim/after, ~/.vsnip)"
}

install_module() {
  local mod="$1"

  if [[ "$mod" == "vim" ]]; then
    install_vim_module
    return 0
  fi

  local mod_src="$SRC_DIR/$mod"
  local mod_dst="$DEST_DIR/$mod"

  if [[ ! -d "$mod_src" ]]; then
    err "Missing source directory for module: $mod ($mod_src)"
    exit 1
  fi

  info "Deploying $mod ($MODE)..."

  # For shared system config dirs, install per-file so unrelated local files stay intact.
  case "$mod" in
    environment.d|gtk-3.0|gtk-4.0|fish)
      while IFS= read -r -d '' file; do
        local rel="${file#"$mod_src"/}"
        deploy_path "$file" "$mod_dst/$rel" "config/$mod/$rel"
      done < <(find "$mod_src" -mindepth 1 \( -type f -o -type l \) -print0)
      ;;
    *)
      deploy_path "$mod_src" "$mod_dst" "config/$mod"
      ;;
  esac
  success "$mod configs deployed -> $mod_dst"
}

# ------------------------------------------------------------------------------
# Automated Post-Install Hooks
# ------------------------------------------------------------------------------
has_selected_module() {
  local needle="$1"
  local m
  for m in "${MODULES[@]}"; do
    [[ "$m" == "$needle" ]] && return 0
  done
  return 1
}

run_post_install() {
  local did_post=0

  # 1. Refresh font cache if fontconfig or kitty was installed
  if has_selected_module "fontconfig" || has_selected_module "kitty"; then
    if command -v fc-cache >/dev/null 2>&1; then
      if [[ "$did_post" -eq 0 ]]; then section "Post-Install Setup"; did_post=1; fi
      if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[dry-run] Would refresh font cache (fc-cache -f)"
      else
        info "Refreshing font cache (fc-cache -f)..."
        fc-cache -f && success "Font cache updated" || warn "fc-cache returned a non-zero exit code"
      fi
    fi
  fi

  # 2. Bootstrap vim-plug & install all Vim plugins automatically
  if has_selected_module "vim"; then
    if [[ "$did_post" -eq 0 ]]; then section "Post-Install Setup"; did_post=1; fi
    local plug_path="$HOME/.vim/autoload/plug.vim"
    if [[ ! -f "$plug_path" ]]; then
      if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[dry-run] Would download vim-plug to $plug_path"
      elif command -v curl >/dev/null 2>&1; then
        info "Downloading vim-plug..."
        mkdir -p "$(dirname "$plug_path")"
        curl -fsSLo "$plug_path" \
          https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim \
          && success "vim-plug installed" \
          || warn "Failed to download vim-plug (check internet connection)"
      else
        warn "curl not found — cannot download vim-plug automatically."
      fi
    fi

    if [[ -f "$plug_path" ]] && command -v vim >/dev/null 2>&1 && command -v git >/dev/null 2>&1; then
      if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[dry-run] Would run Vim plugin installation (vim +'PlugInstall --sync' +qall)"
      else
        info "Installing Vim plugins via vim-plug (this may take a moment)..."
        if vim --not-a-term -Nu "$HOME/.vimrc" -i NONE +'PlugInstall --sync' +qa! </dev/null >/dev/null 2>&1; then
          success "All Vim plugins installed!"
        else
          warn "Automatic Vim plugin install encountered an error — run ':PlugInstall' inside Vim."
        fi
      fi
    fi
  fi

  # 3. Bootstrap Fisher plugins for Fish if Fish was selected
  if has_selected_module "fish"; then
    if command -v fish >/dev/null 2>&1 && command -v curl >/dev/null 2>&1; then
      if [[ ! -f "$DEST_DIR/fish/functions/fisher.fish" ]]; then
        if [[ "$did_post" -eq 0 ]]; then section "Post-Install Setup"; did_post=1; fi
        if [[ "$DRY_RUN" -eq 1 ]]; then
          info "[dry-run] Would bootstrap Fisher & Fish plugins"
        else
          info "Installing Fisher & Fish plugins..."
          if fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update' >/dev/null 2>&1; then
            success "Fisher plugins installed"
          else
            warn "Skipped Fisher plugin install (offline or unavailable)"
          fi
        fi
      fi
    fi
  fi
}

# ------------------------------------------------------------------------------
# Main Execution
# ------------------------------------------------------------------------------
if [[ "$SELECT_ALL" -eq 1 ]]; then
  MODULES=("${ALL_MODULES[@]}")
elif [[ ${#MODULES[@]} -eq 0 ]]; then
  if [[ -t 1 && -r /dev/tty ]]; then
    run_interactive_menu
  else
    err "Non-interactive environment detected with no modules specified."
    echo "Pass module names (e.g. './install.sh kitty fish vim') or '--all'." >&2
    exit 1
  fi
fi

echo ""
section "Installation Plan"
info "Selected modules (${#MODULES[@]}): ${C_TEAL}${MODULES[*]}${C_RESET}"
info "Deploy mode:       ${C_TEAL}${MODE}${C_RESET}"
info "Install deps:      ${C_TEAL}$([[ "$INSTALL_DEPS" -eq 1 ]] && echo "yes" || echo "no")${C_RESET}"
[[ "$DRY_RUN" -eq 1 ]] && warn "DRY-RUN enabled — no changes will be written."

# Step 1: Dependencies
if [[ "$INSTALL_DEPS" -eq 1 ]]; then
  install_dependencies
fi

# Step 2: Config files
if [[ "$DEPS_ONLY" -eq 0 ]]; then
  section "Deploying Configuration Files"
  [[ "$DRY_RUN" -eq 0 ]] && mkdir -p "$DEST_DIR"
  for mod in "${MODULES[@]}"; do
    install_module "$mod"
  done

  # Step 3: Post-install automation
  run_post_install
fi

echo ""
printf "%b%b╭──────────────────────────────────────────────────────────────────────────────╮%b\n" "$C_BOLD" "$C_GREEN" "$C_RESET"
printf "%b%b│%b  %b✓ All done! Your selected dotfiles & dependencies are ready to use.%b         %b│%b\n" "$C_BOLD" "$C_GREEN" "$C_RESET" "$C_BOLD$C_GREEN" "$C_RESET" "$C_BOLD$C_GREEN" "$C_RESET"
printf "%b%b╰──────────────────────────────────────────────────────────────────────────────╯%b\n" "$C_BOLD" "$C_GREEN" "$C_RESET"

if [[ -d "$BACKUP_DIR" ]]; then
  info "Previous configs backed up to: $BACKUP_DIR"
fi

if has_selected_module "fish" && [[ "$DRY_RUN" -eq 0 && "$DEPS_ONLY" -eq 0 ]]; then
  fish_bin="$(command -v fish || true)"
  if [[ -n "$fish_bin" && "${SHELL:-}" != "$fish_bin" ]]; then
    info "Tip: To make Fish your default shell, run: ${C_TEAL}chsh -s $fish_bin${C_RESET}"
  fi
fi
