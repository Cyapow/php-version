# ---- Project PHP auto-switcher ---------------------------------------------

export PROJECT_PHP_BIN=""
export PROJECT_PHP_VERSION=""
export PROJECT_PHP_VERSION_FILE=""

# Find nearest .php-version in current dir or parent dirs
_find_nearest_php_version_file() {
  local dir="$PWD"

  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/.php-version" ]]; then
      echo "$dir/.php-version"
      return 0
    fi
    dir="$(dirname "$dir")"
  done

  return 1
}

# Read PHP_VERSION from .php-version
_read_php_version_from_file() {
  local version_file="$1"
  # Read the first line from the file and trim leading/trailing whitespace
  if [[ -f "$version_file" ]]; then
    sed 's/^[[:space:]]*//;s/[[:space:]]*$//' "$version_file" | head -n 1
  fi
}

# Convert 8.2 -> 82
_php_version_compact() {
  echo "$1" | tr -d '.'
}

# Locate a PHP binary for the requested version
_find_php_binary() {
  local version="$1"
  local compact
  compact="$(_php_version_compact "$version")"

  local herd_dir="$HOME/Library/Application Support/Herd/bin"

  # 1) Prefer Herd
  if [[ -d "$herd_dir" ]]; then
    local candidates=(
      "$herd_dir/php$compact"
      "$herd_dir/php${version}"
      "$herd_dir/php-$version"
    )

    local candidate
    for candidate in "${candidates[@]}"; do
      if [[ -x "$candidate" ]]; then
        echo "$candidate"
        return 0
      fi
    done
  fi

  # 2) Homebrew standard locations
  local brew_paths=(
    "/opt/homebrew/opt/php@${version}/bin/php"
    "/usr/local/opt/php@${version}/bin/php"
  )

  local path
  for path in "${brew_paths[@]}"; do
    if [[ -x "$path" ]]; then
      echo "$path"
      return 0
    fi
  done

  return 1
}

# Attempt to install missing PHP version with Homebrew
_install_php_with_brew() {
  local version="$1"

  if command -v herd >/dev/null 2>&1; then
    echo "[php-switch] Installing PHP $version via Herd..."
    herd php:install "$version"
    return $?
  fi

  if command -v brew >/dev/null 2>&1; then
    echo "[php-switch] Installing PHP $version via Homebrew..."
    brew install "php@${version}"
    return $?
  fi

  echo "[php-switch] Neither Herd nor Homebrew is available for installing PHP $version"
  return 1
}

# Activate project PHP
_activate_project_php() {
  local version_file php_version php_bin

  version_file="$(_find_nearest_php_version_file)" || {
    PROJECT_PHP_BIN=""
    PROJECT_PHP_VERSION=""
    PROJECT_PHP_VERSION_FILE=""
    return 0
  }

  php_version="$(_read_php_version_from_file "$version_file")"

  if [[ -z "$php_version" ]]; then
    PROJECT_PHP_BIN=""
    PROJECT_PHP_VERSION=""
    PROJECT_PHP_VERSION_FILE="$version_file"
    return 0
  fi

  php_bin="$(_find_php_binary "$php_version")"

  if [[ -z "$php_bin" ]]; then
    _install_php_with_brew "$php_version" >/dev/null 2>&1
    php_bin="$(_find_php_binary "$php_version")"
  fi

  if [[ -n "$php_bin" ]]; then
    # Only print when something changed
    if [[ "$PROJECT_PHP_BIN" != "$php_bin" ]]; then
      echo "[php-switch] Using PHP $php_version -> $php_bin"
    fi

    PROJECT_PHP_BIN="$php_bin"
    PROJECT_PHP_VERSION="$php_version"
    PROJECT_PHP_VERSION_FILE="$version_file"
  else
    echo "[php-switch] Could not resolve PHP $php_version from $version_file"
    PROJECT_PHP_BIN=""
    PROJECT_PHP_VERSION=""
    PROJECT_PHP_VERSION_FILE="$version_file"
  fi
}

# php wrapper
php() {
  if [[ -n "$PROJECT_PHP_BIN" && -x "$PROJECT_PHP_BIN" ]]; then
    "$PROJECT_PHP_BIN" "$@"
  else
    command php "$@"
  fi
}

# composer wrapper
composer() {
  local composer_bin
  composer_bin="$(whence -p composer || echo /opt/homebrew/bin/composer)"

  if [[ -z "$composer_bin" ]]; then
    echo "composer not found in PATH"
    return 127
  fi

  if [[ -n "$PROJECT_PHP_BIN" && -x "$PROJECT_PHP_BIN" ]]; then
    "$PROJECT_PHP_BIN" "$composer_bin" "$@"
  else
    command composer "$@"
  fi
}

# Trigger on cd in zsh
autoload -U add-zsh-hook
add-zsh-hook chpwd _activate_project_php

# Trigger for the current shell session immediately
_activate_project_php
