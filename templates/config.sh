#!/bin/bash

# Laravel Project Setup Script Configuration
# This file contains configurable settings for the Laravel setup script

# Environment detection for Telescope registration
# Add or remove environments as needed
TELESCOPE_ENVIRONMENTS=("local" "testing" "development")

# Default Laravel version (empty means latest)
LARAVEL_VERSION=""

# Default packages to install
INSTALL_PASSPORT=true
INSTALL_TELESCOPE=true
INSTALL_LARAVEL_MODULES=true

# Merge plugin configuration
MERGE_PLUGIN_INCLUDES=("Modules/*/composer.json")

# Future: Custom .env template path
# CUSTOM_ENV_TEMPLATE=""
