#!/bin/bash
# Teeny Gauge Installation Script

set -e  # Exit on error

# Get script directory and change to it
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Configuration
TL=""  # To be set from teeny-linux vars.sh
INSTALL_DIR=build
WEB_DIR="www"
SERVICE_PORT="${SERVICE_PORT:-9090}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_dependencies() {
    if [ ! -w "$TOP" ]; then
        log_error "No write access to path: $TOP"
        exit 1
    fi
	# Run ReqCheck.sh from teeny-linux project
	log_info "Running requirements check from teeny-linux project..."
	if [ ! -f "$TL/ReqCheck.sh" ]; then
		log_error "ReqCheck.sh not found in teeny-linux project: $TOP"
		exit 1
	fi

	# Execute ReqCheck.sh in its directory context
	(cd "$TL" && ./ReqCheck.sh)
	if [ $? -ne 0 ]; then
		log_error "Requirements check failed. Cannot continue with installation."
		exit 1
	fi

}

create_directories() {
    log_info "Creating installation directories..."
    mkdir -p "$TOP/$INSTALL_DIR"
	mkdir -p "$TOP/$INSTALL_DIR/$WEB_DIR"
	log_info "Directories created at $TOP/$INSTALL_DIR and $TOP/$INSTALL_DIR/$WEB_DIR"
}

install_files() {
    log_info "Installing files..."
    
    # Copy package files (recursive, includes all subfolders)
    if [ -d "pkg" ] && [ "$(ls -A pkg)" ]; then
        cp -rv pkg/* "$TOP"/"$INSTALL_DIR/" || {
            log_error "Failed to copy package files"
            exit 1
        }
    fi
    log_info "Package files installed to $INSTALL_DIR"
    # Copy resources
    if [ -d "resources" ] && [ "$(ls -A resources)" ]; then
        cp -r resources/* "$TOP"/"$INSTALL_DIR/$WEB_DIR/"
    fi
    log_info "Files installed to $INSTALL_DIR and $INSTALL_DIR/$WEB_DIR"
    # Set permissions
    #chmod -R 755 "$TOP"/"$INSTALL_DIR"
    #chmod -R 644 "$TOP"/"$INSTALL_DIR/$WEB_DIR"
    #find "$TOP"/"$INSTALL_DIR/$WEB_DIR" -type d -exec chmod 755 {} \;

}


uninstall() {
    log_info "Uninstalling Teeny Gauge..."
    
    #rm -rf "$TOP"/"$INSTALL_DIR"	# Commented out to preserve other files in INSTALL_DIR
    rm -rf "$TOP"/"$INSTALL_DIR/$WEB_DIR"
    
    log_info "Uninstall complete"
}

# Main installation process
main() {
	if [ $# -le 1 ]; then
        echo "Usage: $0 {install|uninstall|reinstall} <teenylinux project path>"
        echo "Required arguments:"
        echo "  command: install|uninstall|reinstall"
        echo "  path: teenylinux project path, which points to build path (must exist and be writable)"
        exit 1
    fi
    
    if [ $# -eq 2 ]; then
        if [ ! -e "$2" ]; then
            log_error "Path does not exist: $2"
            exit 1
        fi
		if [ ! -f "$2/vars.sh" ]; then
            log_error "vars.sh not found in: $2"
            log_error "Please point to the teenylinux project path"
            exit 1
        fi
		TL=$2
		. $TL/vars.sh
		if [ ! -w "$TL" ]; then
            log_error "No write access to path: $TL"
            exit 1
        fi
		log_info "Using teenylinux project path: $TL"
		log_info "Using installation path: $TOP/$INSTALL_DIR"
	else
		log_error "Too many arguments provided."
		exit 1
    fi
    
    case "${1:-install}" in
        install)
            log_info "Installing Teeny Gauge..."
            check_dependencies
            create_directories
            install_files
            log_info "Installation complete!"
            ;;
        uninstall)
            uninstall
            ;;
        reinstall)
            uninstall
            main install
            ;;
        *)
            echo "Usage: $0 {install|uninstall|reinstall} <installation_path>"
            exit 1
            ;;
    esac
}

main "$@"