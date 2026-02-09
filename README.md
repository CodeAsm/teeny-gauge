# Teeny Gauge

Teeny Gauge is a lightweight web-based management interface for minimal Linux distributions. While inspired by [Cockpit](https://cockpit-project.org/), it is designed as a simplified alternative focused on basic system management.

## Overview

This project provides an experimental web GUI for controlling compact Linux-based systems. It is intentionally minimal in scope and does not include features such as:
- Plugin/addon support
- Advanced automation tools
- Remote SSH management for multiple servers

What we do offer is:
- network settings
- ssh service status, start and stopping
- user management
- disk usage overview
- system statistics
- and more to come

**Note:** Other projects may offer more comprehensive features and enhanced security. Teeny Gauge is designed for simple, single-system management scenarios.

## Building


sudo ./installpkg.sh install      # Install
sudo ./installpkg.sh uninstall    # Remove
sudo ./installpkg.sh reinstall    # Reinstall

## Install

for example:
```sh
./installpkg.sh install /home/codeasm/emulation/linux/teeny-linux/
```

## Usage

Default username is ''admin'' and password is ''admin''
make a server side hash with:
```sh
busybox httpd -m admin
```

for now, run the server with:
```sh
httpd -p 8080 -h /www -c /etc/httpd.conf
```

## Acknowledgment
