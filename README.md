# Laravel Project Setup Script

Automated script to create a new Laravel project with pre-configured packages and settings.

## Features

- ✅ **Laravel Framework** - Latest version
- ✅ **Laravel Passport** - Modern API Authentication (via `install:api --passport`)
- ✅ **Laravel Telescope** - Conditionally registered for development environments
- ✅ **Laravel-modules** - Modular architecture support
- ✅ **Composer Merge Plugin** - Automatic module composer.json merging
- ✅ **Non-interactive** - Zero prompts, fully automated
- ✅ **Configurable** - Template-based customization

## Quick Start

```bash
# Make script executable
chmod +x new-laravel-project.sh

# Create a new Laravel project
./new-laravel-project.sh my-app

# Or with a custom path
./new-laravel-project.sh ./projects/my-api
./new-laravel-project.sh /full/path/to/project
```

## Directory Structure

```
automations/
├── new-laravel-project.sh          # Main script
├── templates/                      # External templates
│   ├── AppServiceProvider.php      # Custom AppServiceProvider template
│   ├── ModulesREADME.md           # Modules directory documentation
│   └── config.sh                   # Script configuration
└── README.md                       # This file
```

## Customization

### Modify Templates

Edit files in the `templates/` directory to customize:

- **AppServiceProvider.php** - Service provider configuration
- **ModulesREADME.md** - Module documentation
- **config.sh** - Script behavior and settings

### Configuration Options

Edit `templates/config.sh` to customize:

```bash
# Telescope environments
TELESCOPE_ENVIRONMENTS=("local" "testing" "development")

# Package installation flags
INSTALL_PASSPORT=true
INSTALL_TELESCOPE=true
INSTALL_LARAVEL_MODULES=true

# Merge plugin includes
MERGE_PLUGIN_INCLUDES=("Modules/*/composer.json")
```

## What the Script Does

1. **Validates prerequisites** (PHP 8.1+, Composer, templates)
2. **Creates Laravel project** at specified location
3. **Installs Passport** with modern Laravel 11.x method
4. **Configures Telescope** for conditional environment loading
5. **Installs Laravel-modules** with merge-plugin support
6. **Sets up proper permissions** and directory structure

## Requirements

- PHP 8.1 or higher
- Composer
- Git (for Laravel project creation)

## Troubleshooting

### Template Files Missing
Ensure all template files exist in the `templates/` directory alongside the script.

### Permission Issues
Run `chmod +x new-laravel-project.sh` to make the script executable.

### Composer Issues
The script runs with `COMPOSER_NO_INTERACTION=1` to avoid prompts. If you encounter issues, check your Composer configuration.

## Future Enhancements

- ✅ Template-based architecture (completed)
- 🔄 Custom .env templates
- 🔄 Additional package options
- 🔄 Database configuration automation
