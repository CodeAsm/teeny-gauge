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
    
    # Copy package files (recursive, includes all subfolders) except init
    if [ -d "pkg" ] && [ "$(ls -A pkg)" ]; then
        # Copy everything except init first
        for item in pkg/*; do
            if [ "$(basename "$item")" != "init" ]; then
                cp -rv "$item" "$TOP"/"$INSTALL_DIR/" || {
                    log_error "Failed to copy package files"
                    exit 1
                }
            fi
        done
    fi
    log_info "Package files installed to $INSTALL_DIR"
    
    # Process init file with variable substitution
    if [ -f "pkg/init" ]; then
        log_info "Processing init file with system variables..."
        log_info "IP: ${IP:-not set}, GATEWAY: ${GATEWAY:-not set}, HOSTNAME: ${HOSTNAME:-not set}"
        
        # Create init file with substituted variables
        sed -e "s|\$IP|${IP}|g" \
            -e "s|\${IP}|${IP}|g" \
            -e "s|\$GATEWAY|${GATEWAY}|g" \
            -e "s|\${GATEWAY}|${GATEWAY}|g" \
            -e "s|\$HOSTNAME|${HOSTNAME}|g" \
            -e "s|\${HOSTNAME}|${HOSTNAME}|g" \
            -e "s|\$LOGINREQUIRED|${LOGINREQUIRED}|g" \
            -e "s|\${LOGINREQUIRED}|${LOGINREQUIRED}|g" \
            pkg/init > "$TOP"/"$INSTALL_DIR"/init
        
        chmod +x "$TOP"/"$INSTALL_DIR"/init
        log_info "Init file processed and installed"
    fi
    
    # Copy resources
    if [ -d "resources" ] && [ "$(ls -A resources)" ]; then
        cp -r resources/* "$TOP"/"$INSTALL_DIR/$WEB_DIR/"
    fi
    log_info "Files installed to $INSTALL_DIR and $INSTALL_DIR/$WEB_DIR"
    
    # Set execute permissions on init.d scripts
    if [ -d "$TOP/$INSTALL_DIR/etc/init.d" ]; then
        chmod +x "$TOP/$INSTALL_DIR/etc/init.d"/* 2>/dev/null || true
        log_info "Service scripts made executable"
    fi
    
    # Set execute permission on rc.local
    if [ -f "$TOP/$INSTALL_DIR/etc/rc.local" ]; then
        chmod +x "$TOP/$INSTALL_DIR/etc/rc.local" 2>/dev/null || true
    fi
    
    # Set execute permissions on CGI scripts
    if [ -d "$TOP/$INSTALL_DIR/$WEB_DIR/cgi-bin" ]; then
        chmod +x "$TOP/$INSTALL_DIR/$WEB_DIR/cgi-bin"/* 2>/dev/null || true
        log_info "CGI scripts made executable"
    fi
    
    # Set basic permissions (non-recursive to avoid issues)
    chmod 755 "$TOP"/"$INSTALL_DIR" 2>/dev/null || true
    if [ -d "$TOP/$INSTALL_DIR/$WEB_DIR" ]; then
        find "$TOP"/"$INSTALL_DIR/$WEB_DIR" -type d -exec chmod 755 {} \; 2>/dev/null || true
        find "$TOP"/"$INSTALL_DIR/$WEB_DIR" -type f -name "*.html" -exec chmod 644 {} \; 2>/dev/null || true
        find "$TOP"/"$INSTALL_DIR/$WEB_DIR" -type f -name "*.css" -exec chmod 644 {} \; 2>/dev/null || true
        find "$TOP"/"$INSTALL_DIR/$WEB_DIR" -type f -name "*.js" -exec chmod 644 {} \; 2>/dev/null || true
    fi
    
    # Add dpkg status entry for teeny-gauge
    log_info "Adding teeny-gauge to dpkg status..."
    mkdir -pv "$TOP/$INSTALL_DIR/var/lib/dpkg"
    touch "$TOP/$INSTALL_DIR/var/lib/dpkg/status"
    
    # Get version from git
    GAUGE_VERSION="unknown"
    if [ -d ".git" ]; then
        GAUGE_VERSION=$(git describe --tags --always 2>/dev/null || git rev-parse --short HEAD 2>/dev/null || echo "unknown")
    fi
    
    # Append teeny-gauge entry to dpkg status
    cat << EOF >> "$TOP/$INSTALL_DIR/var/lib/dpkg/status"
Package: teeny-gauge
Status: install ok installed
Priority: optional
Section: web
Version: $GAUGE_VERSION

EOF
    log_info "Added teeny-gauge version $GAUGE_VERSION to dpkg status"

	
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