# Teeny Gauge Service System

This package includes a SysV-style init system with service management capabilities.

## Overview

The init system provides:
- Automatic service startup and shutdown
- Service control via init.d scripts
- Network configuration with IP, Gateway, and Hostname from teeny-linux vars
- Graceful shutdown handling
- Login shell access

## Directory Structure

```
/etc/init.d/       - Service scripts
/etc/rc.d/         - Symlinks to enabled services
/etc/rc.local      - Custom startup script
```

## Included Services

### httpd (Teeny Gauge Web Interface)
- **Purpose**: Serves the Teeny Gauge web interface
- **Port**: 8080 (default)
- **Web Root**: /www
- **Auto-enabled**: Yes (symlink in /etc/rc.d/)

### dropbear (SSH Server)
- **Purpose**: Provides SSH remote access
- **Port**: 22 (default)
- **Auto-enabled**: No (create symlink in /etc/rc.d/ to enable)

## Service Management

### Starting a Service
```bash
/etc/init.d/httpd start
```

### Stopping a Service
```bash
/etc/init.d/httpd stop
```

### Restarting a Service
```bash
/etc/init.d/httpd restart
```

### Checking Service Status
```bash
/etc/init.d/httpd status
```

## Enabling/Disabling Services

### Enable a service at boot:
```bash
ln -s /etc/init.d/dropbear /etc/rc.d/dropbear
```

### Disable a service at boot:
```bash
rm /etc/rc.d/dropbear
```

## Creating New Services

Create a new script in `/etc/init.d/` with the following structure:

```bash
#!/bin/sh
NAME=myservice
DESC="My Service Description"
PIDFILE=/var/run/myservice.pid

case "$1" in
    start)
        echo "Starting $DESC..."
        # Start your service here
        ;;
    stop)
        echo "Stopping $DESC..."
        # Stop your service here
        ;;
    restart)
        $0 stop
        sleep 1
        $0 start
        ;;
    status)
        # Check if service is running
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|status}"
        exit 1
        ;;
esac
```

Make it executable:
```bash
chmod +x /etc/init.d/myservice
```

Enable it:
```bash
ln -s /etc/init.d/myservice /etc/rc.d/myservice
```

## Network Configuration

During installation, the init script is configured with:
- **IP**: From teeny-linux vars.sh
- **GATEWAY**: From teeny-linux vars.sh
- **HOSTNAME**: From teeny-linux vars.sh
- **LOGINREQUIRED**: From teeny-linux vars.sh

These values are hardcoded during `installpkg.sh`, so changes require reinstallation.

## Boot Sequence

1. Mount essential filesystems (dev, proc, sys, tmp)
2. Configure network (lo, eth0 with IP/Gateway)
3. Set hostname
4. Start enabled services from /etc/rc.d/
5. Run /etc/rc.local if present
6. Display welcome message and service status
7. Start login shell

## Custom Initialization

Add custom commands to `/etc/rc.local` for site-specific initialization tasks that should run after services start.

## Troubleshooting

### Service won't start
- Check if the binary exists: `which httpd` or `which dropbear`
- Check permissions: `ls -l /etc/init.d/httpd`
- Run manually: `/etc/init.d/httpd start`

### Service doesn't start at boot
- Check for symlink: `ls -l /etc/rc.d/`
- Create if missing: `ln -s /etc/init.d/httpd /etc/rc.d/httpd`

### Check running services
```bash
ps aux | grep httpd
ps aux | grep dropbear
```

### View service status at boot
The init system displays all enabled services and their status during boot.
