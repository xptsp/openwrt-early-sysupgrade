# early-sysupgrade

An OpenWrt package for tackling difficult firmware upgrades by flashing during preinit, before normal init scripts start.

## How it works

1. The wrapper at `/sbin/sysupgrade` validates the image with `/sbin/sysupgrade.real -T`.
2. It stages the image, flags, and any backup supplied with `-f` in `/overlay/.early-sysupgrade`, syncs storage, and schedules a reboot.
3. During preinit, the hook copies the image and optional backup to `/tmp`, removes the staging directory, and validates the RAM copy.
4. If validation succeeds, the hook runs `/sbin/sysupgrade.real -v` with the saved flags and image. A staged backup is passed with `-f`.

Help, backup creation, listing, restore, and test operations pass directly to the original sysupgrade. The wrapper can also intercept LuCI upgrades that invoke `/sbin/sysupgrade`.

## Build and install

Place this repository in an OpenWrt build tree under `package/early-sysupgrade`. Select `Utilities → early-sysupgrade` in `make menuconfig` and build the firmware, or compile the package alone from the build tree.

```sh
make package/early-sysupgrade/compile V=s
```

Install the resulting package using the package manager for your OpenWrt release. The package installs a UCI defaults script that moves the original `/sbin/sysupgrade` to `/sbin/sysupgrade.real` and replaces it with a symlink to the wrapper. When included in firmware, the defaults script runs during first-boot configuration.

The diversion only runs if `/sbin/sysupgrade` is a regular file and not a symlink. Check that it is active before upgrading.

```sh
ls -l /sbin/sysupgrade /sbin/sysupgrade.real /usr/libexec/early-sysupgrade-wrapper
```

The repository also includes `files/install-early-sysupgrade` as a standalone root installer. It writes the hook and wrapper directly to their system paths and performs the same diversion. It is not installed by the package Makefile. Review it before running it on a router.

## Usage

With a compatible firmware image already on the router:

```sh
# Test without rebooting
/sbin/sysupgrade -T /tmp/firmware.bin

# Stage the image and reboot to flash it
/sbin/sysupgrade /tmp/firmware.bin
```

Simple flags such as `-n` are saved for the preinit invocation. To supply a configuration backup, use `-f /path/to/backup.tgz`. The wrapper handles a separate argument for `-f`; other options that take values may be misinterpreted because the last non-flag argument is treated as the image path.

## Requirements and precautions

- The device needs persistent writable `/overlay` storage that is accessible during preinit, with enough space for the image and optional backup.
- RAM must hold the staged image and optional backup in `/tmp` during preinit. The original sysupgrade executable must also be accessible at `/sbin/sysupgrade.real` at that point.
- Flashing can erase data or render a device unbootable. Verify device compatibility, back up configuration, and prepare a recovery method before testing.
- The hook removes the staging directory before the second validation to reduce repeated boot attempts. A copy failure leaves the staged files in place for a subsequent boot. A validation failure removes the RAM copies and returns without flashing.

## Files

- `Makefile` defines the OpenWrt package and installation paths.
- `files/99-early-sysupgrade` diverts the standard sysupgrade command through UCI defaults.
- `files/early-sysupgrade-wrapper` validates and stages upgrades.
- `files/85_early_sysupgrade` registers the preinit hook.
- `files/install-early-sysupgrade` provides a standalone installer.
