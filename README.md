# Teeny Gauge

Teeny Gauge is a lightweight web-based management interface for minimal Linux distributions. While inspired by [Cockpit](https://cockpit-project.org/), it is designed as a simplified alternative focused on basic system management.

> ⚠️ **Warning**
>
> DO NOT EXPOSE TO INTERNET, do not allow outside world to connect. 
>
> CHANGE Default password and username, !! NO PROTECTION AGAINST Remote code execution !!!
>
> **This project is in its early phases of development and is dangerous if exposed to the internet. Use at your own risk.**

If you need a working and "safer" option, go look at: [Cockpit](https://cockpit-project.org/)

## Overview

This project provides an experimental web GUI for controlling compact Linux-based systems. It is intentionally minimal in scope and does not include features such as:
- Plugin/addon support
- Advanced automation tools
- Remote SSH management for multiple servers

What we do offer is:
- network settings
- service status, start and stopping
- user management
- disk usage overview
- system statistics
- and more to come

**Note:** Other projects may offer more comprehensive features and enhanced security. Teeny Gauge is designed for simple, single-system management scenarios.

## Building

```sh
sudo ./installpkg.sh install      # Install
sudo ./installpkg.sh uninstall    # Remove
sudo ./installpkg.sh reinstall    # Reinstall
```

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
