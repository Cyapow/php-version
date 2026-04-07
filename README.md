# php-v

A lightweight directory-based PHP version switcher, inspired by tools like `nvm`. 

When you navigate to a directory containing a `.php-version` file, `php-v` automatically updates your environment to use the specified PHP version. This affects `php`, `composer`, and any other tools that rely on the `php` executable in your `PATH`.

`php-v` intelligently checks for PHP installations from:
1. **Laravel Herd** (macOS)
2. **Homebrew**

If the requested version is not installed, it will attempt to install it via `herd php:install <version>` or fallback to `brew install php@<version>`.

## Installation

1. Place the `php-v.sh` script in a convenient location, e.g., `~/.php-v.sh`.
   ```bash
   cp php-v.sh ~/.php-v.sh
   ```

2. Source the script in your shell configuration file.

   **For Zsh (default on modern macOS):**
   Add the following line to your `~/.zshrc`:
   ```bash
   source ~/.php-v.sh
   ```

   **For Bash:**
   Add the following line to your `~/.bashrc` or `~/.bash_profile`:
   ```bash
   source ~/.php-v.sh
   ```

3. Restart your terminal or reload your config:
   ```bash
   source ~/.zshrc # or ~/.bashrc
   ```

## Usage

### Automatic Switching
Create a `.php-version` file in the root of your project containing just the version number (e.g., `8.2` or `8.3`).

```bash
echo "8.2" > .php-version
```

When you `cd` into this directory, your terminal will automatically switch to PHP 8.2:

```bash
$ cd my-project
Found .php-version (8.2)
Switched to PHP 8.2
$ php -v
PHP 8.2.x ...
```

### Manual Switching
You can manually switch to a specific version at any time using the `php_use` command:

```bash
$ php_use 8.1
Switched to PHP 8.1
```

## How it works
1. It reads the `.php-version` file when your current working directory changes.
2. It looks for the PHP binary in Laravel Herd's paths.
3. If not found in Herd, it checks Homebrew paths.
4. If missing entirely, it attempts to install it via Herd or Homebrew.
5. It prepends the located PHP `bin` directory to your current shell's `PATH`. This ensures that typing `php`, `composer`, etc., uses the targeted version without affecting the global system outside of that terminal session.
