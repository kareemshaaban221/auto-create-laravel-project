#!/bin/bash

# Laravel Project Setup Script
# Creates a new Laravel project with Passport, Telescope, and Laravel-modules
# Usage: ./new-laravel-project.sh <project-name-or-path>

set -e  # Exit on any error

# Set environment variables for non-interactive composer operations
export COMPOSER_ALLOW_SUPERUSER=1
export COMPOSER_NO_INTERACTION=1

# Get script directory for template files
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/templates"

# Load configuration if available
CONFIG_FILE="$TEMPLATES_DIR/config.sh"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Validate prerequisites and template files
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    if ! command_exists composer; then
        print_error "Composer is not installed. Please install Composer first."
        exit 1
    fi
    
    if ! command_exists php; then
        print_error "PHP is not installed. Please install PHP first."
        exit 1
    fi
    
    # Check PHP version (Laravel requires PHP 8.1+)
    PHP_VERSION=$(php -r "echo PHP_VERSION;" | cut -d. -f1,2)
    if (( $(echo "$PHP_VERSION < 8.1" | bc -l) )); then
        print_error "Laravel requires PHP 8.1 or higher. Current version: $PHP_VERSION"
        exit 1
    fi
    
    # Check if template files exist
    if [ ! -d "$TEMPLATES_DIR" ]; then
        print_error "Templates directory not found: $TEMPLATES_DIR"
        print_error "Please ensure the templates directory exists alongside this script."
        exit 1
    fi
    
    local required_templates=(
        "$TEMPLATES_DIR/AppServiceProvider.php"
        "$TEMPLATES_DIR/ModulesREADME.md"
        "$TEMPLATES_DIR/config.sh"
    )
    
    for template in "${required_templates[@]}"; do
        if [ ! -f "$template" ]; then
            print_error "Template file not found: $template"
            exit 1
        fi
    done
    
    print_success "Prerequisites and templates check passed"
}

# Validate input arguments
validate_input() {
    if [ $# -eq 0 ]; then
        print_error "Usage: $0 <project-name-or-path>"
        print_error "Examples:"
        print_error "  $0 my-app"
        print_error "  $0 ./projects/my-app"
        print_error "  $0 /full/path/to/my-app"
        exit 1
    fi
}

# Parse project path and name
parse_project_path() {
    local input_path="$1"
    
    # Convert to absolute path
    if [[ "$input_path" = /* ]]; then
        # Already absolute path
        PROJECT_FULL_PATH="$input_path"
    else
        # Relative path or just name
        PROJECT_FULL_PATH="$(pwd)/$input_path"
    fi
    
    # Extract project name from path
    PROJECT_NAME=$(basename "$PROJECT_FULL_PATH")
    PROJECT_DIR=$(dirname "$PROJECT_FULL_PATH")
    
    print_status "Project will be created at: $PROJECT_FULL_PATH"
    print_status "Project name: $PROJECT_NAME"
    
    # Check if project directory already exists
    if [ -d "$PROJECT_FULL_PATH" ]; then
        print_error "Directory $PROJECT_FULL_PATH already exists!"
        exit 1
    fi
    
    # Check if parent directory exists, create if it doesn't
    if [ ! -d "$PROJECT_DIR" ]; then
        print_status "Creating parent directory: $PROJECT_DIR"
        mkdir -p "$PROJECT_DIR"
    fi
}

# Create Laravel project
create_laravel_project() {
    print_status "Creating Laravel project: $PROJECT_NAME"
    
    cd "$PROJECT_DIR"
    composer create-project laravel/laravel "$PROJECT_NAME" --prefer-dist --no-interaction
    
    if [ ! -d "$PROJECT_FULL_PATH" ]; then
        print_error "Failed to create Laravel project"
        exit 1
    fi
    
    cd "$PROJECT_FULL_PATH"
    print_success "Laravel project created successfully"
}

# Install Laravel Passport
install_passport() {
    print_status "Installing Laravel Passport..."
    
    # Install Passport package
    composer require laravel/passport --no-interaction
    
    # Use the modern Laravel 11.x installation method
    print_status "Setting up API authentication with Passport..."
    php artisan install:api --passport
    
    # Update User model to include HasApiTokens trait
    print_status "Configuring User model..."
    configure_user_model_for_passport
    
    # Configure auth guard for API
    print_status "Configuring API authentication guard..."
    configure_auth_guard_for_passport
    
    print_success "Laravel Passport installed and configured successfully"
}

# Configure User model for Passport
configure_user_model_for_passport() {
    local user_model="app/Models/User.php"
    
    if [ -f "$user_model" ]; then
        # Backup original User model
        cp "$user_model" "$user_model.backup"
        
        # Add HasApiTokens trait if not already present
        if ! grep -q "HasApiTokens" "$user_model"; then
            # Add the import
            sed -i '/use Illuminate\\Foundation\\Auth\\User as Authenticatable;/a use Laravel\\Passport\\HasApiTokens;' "$user_model"
            
            # Add the trait to the class
            sed -i '/use HasFactory, Notifiable;/c\    use HasApiTokens, HasFactory, Notifiable;' "$user_model"
            
            print_status "HasApiTokens trait added to User model"
        else
            print_status "HasApiTokens trait already present in User model"
        fi
    else
        print_warning "User model not found at expected location: $user_model"
    fi
}

# Configure auth guard for Passport
configure_auth_guard_for_passport() {
    local auth_config="config/auth.php"
    
    if [ -f "$auth_config" ]; then
        # Backup original auth config
        cp "$auth_config" "$auth_config.backup"
        
        # Update API guard driver to use passport
        sed -i "s/'driver' => 'token'/'driver' => 'passport'/g" "$auth_config"
        
        print_status "API guard configured to use Passport"
    else
        print_warning "Auth config not found at expected location: $auth_config"
    fi
}

# Configure environment and keys
setup_env_and_keys() {
    print_status "Configuring environment and generating keys..."
    
    # Generate application key (usually done automatically, but ensuring it's done)
    php artisan key:generate --force
    
    # TODO: Future enhancement - replace with custom .env template
    # For now, we'll work with the default Laravel .env file
    print_status "Using default Laravel .env configuration"
    print_warning "Future enhancement: Custom .env template will be supported"
    
    print_success "Environment and keys configured"
}

# Install Laravel Telescope
install_telescope() {
    print_status "Installing Laravel Telescope..."
    
    composer require laravel/telescope --dev --no-interaction
    
    # Publish Telescope assets
    php artisan telescope:install
    
    # Run migrations for Telescope
    php artisan migrate --force
    
    # Configure Telescope for conditional registration
    print_status "Configuring Telescope for environment-based registration..."
    configure_telescope_conditional_registration
    
    print_success "Laravel Telescope installed and configured successfully"
}

# Configure Telescope for conditional registration in AppServiceProvider
configure_telescope_conditional_registration() {
    local app_provider="app/Providers/AppServiceProvider.php"
    local bootstrap_providers="bootstrap/providers.php"
    
    # Update AppServiceProvider to conditionally register Telescope
    if [ -f "$app_provider" ]; then
        # Backup original AppServiceProvider
        cp "$app_provider" "$app_provider.backup"
        
        # Copy template file to replace AppServiceProvider
        cp "$TEMPLATES_DIR/AppServiceProvider.php" "$app_provider"
        
        print_status "AppServiceProvider updated with conditional Telescope registration"
    else
        print_warning "AppServiceProvider not found at expected location: $app_provider"
    fi
    
    # Remove TelescopeServiceProvider from bootstrap/providers.php
    if [ -f "$bootstrap_providers" ]; then
        # Backup original bootstrap providers
        cp "$bootstrap_providers" "$bootstrap_providers.backup"
        
        # Remove TelescopeServiceProvider line
        sed -i '/TelescopeServiceProvider::class,/d' "$bootstrap_providers"
        
        print_status "TelescopeServiceProvider removed from bootstrap/providers.php"
    else
        print_warning "Bootstrap providers file not found at expected location: $bootstrap_providers"
    fi
}

# Install Laravel-modules and configure merge-plugin
install_laravel_modules() {
    print_status "Installing Laravel-modules with merge-plugin configuration..."
    
    # Backup original composer.json
    cp composer.json composer.json.backup
    
    # Pre-configure composer.json to allow the merge plugin FIRST (before any installations)
    print_status "Pre-configuring composer.json for merge-plugin..."
    php -r "
    \$composer = json_decode(file_get_contents('composer.json'), true);
    
    if (!isset(\$composer['config'])) {
        \$composer['config'] = [];
    }
    
    \$composer['config']['allow-plugins'] = [
        'wikimedia/composer-merge-plugin' => true
    ];
    
    if (!isset(\$composer['extra'])) {
        \$composer['extra'] = [];
    }
    
    \$composer['extra']['merge-plugin'] = [
        'include' => [
            'Modules/*/composer.json'
        ]
    ];
    
    file_put_contents('composer.json', json_encode(\$composer, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES));
    "
    
    # Now install laravel-modules (which will automatically install merge-plugin as dependency)
    print_status "Installing Laravel-modules..."
    composer require nwidart/laravel-modules --no-interaction
    
    # Publish the package configuration
    php artisan vendor:publish --provider="Nwidart\Modules\LaravelModulesServiceProvider"
    
    # Create Modules directory
    mkdir -p Modules
    
    # Run composer update to ensure merge-plugin is fully applied
    print_status "Running composer update to apply merge-plugin configuration..."
    composer update --no-interaction
    
    print_success "Laravel-modules and merge-plugin configured successfully"
}

# Final setup and cleanup
final_setup() {
    print_status "Performing final setup..."
    
    # Create a sample module structure documentation
    cp "$TEMPLATES_DIR/ModulesREADME.md" Modules/README.md

    # Set proper permissions
    chmod -R 755 storage bootstrap/cache
    
    print_success "Final setup completed"
}

# Display completion message
show_completion_message() {
    echo ""
    print_success "🎉 Laravel project '$PROJECT_NAME' has been created successfully!"
    echo ""
    echo -e "${BLUE}Project Location:${NC} $PROJECT_FULL_PATH"
    echo ""
    echo -e "${BLUE}Installed Packages:${NC}"
    echo "  ✅ Laravel Framework"
    echo "  ✅ Laravel Passport (Modern API Authentication via install:api)"
    echo "  ✅ Laravel Telescope (Debugging & Monitoring)"
    echo "  ✅ Laravel-modules (Modular Architecture)"
    echo "  ✅ Composer Merge Plugin"
    echo ""
    echo -e "${BLUE}Configurations Applied:${NC}"
    echo "  ✅ User model configured with HasApiTokens trait"
    echo "  ✅ API guard configured to use Passport driver"
    echo "  ✅ Database migrations executed"
    echo "  ✅ Passport encryption keys generated"
    echo "  ✅ Telescope conditionally registered in AppServiceProvider"
    echo "  ✅ Telescope removed from bootstrap providers (environment-based loading)"
    echo ""
    echo -e "${BLUE}Next Steps:${NC}"
    echo "  1. cd $PROJECT_FULL_PATH"
    echo "  2. Configure your database in .env file"
    echo "  3. Create your first module: php artisan module:make YourModuleName"
    echo "  4. Start development server: php artisan serve"
    echo "  5. Test API routes with Passport authentication"
    echo ""
    echo -e "${BLUE}Customization:${NC}"
    echo "  • Edit templates in: $SCRIPT_DIR/templates/"
    echo "  • Modify configuration: $SCRIPT_DIR/templates/config.sh"
    echo "  • Documentation: $SCRIPT_DIR/README.md"
    echo ""
    echo -e "${YELLOW}Note:${NC} Passport installed using modern Laravel 11.x method (install:api --passport)"
    echo -e "${YELLOW}Note:${NC} Telescope conditionally loads only in local/testing/development environments"
    echo -e "${YELLOW}Note:${NC} Telescope is available at /telescope when running in development environments"
    echo -e "${YELLOW}Note:${NC} API routes are ready in routes/api.php with Passport authentication"
    echo -e "${YELLOW}Note:${NC} All composer operations run non-interactively (no prompts required)"
    echo ""
}

# Main execution
main() {
    echo "🚀 Laravel Project Setup Script"
    echo "================================"
    
    validate_input "$@"
    check_prerequisites
    parse_project_path "$1"
    
    # Execute setup steps
    create_laravel_project
    setup_env_and_keys
    install_passport
    install_telescope
    install_laravel_modules
    final_setup
    
    show_completion_message
}

# Run main function with all arguments
main "$@"
