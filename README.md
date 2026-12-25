# early-sysupgrade

An OpenWrt package that stages a firmware image on `/overlay`, reboots, and invokes the standard sysupgrade process during preinit, before normal init scripts start.

## How it works

1. The wrapper at `/usr/sbin/sysupgrade` validates the image using `/sbin/sysupgrade -T`.
2. It copies the image and command-line flags to `/overlay/.early-sysupgrade`, syncs storage, and reboots.
3. The preinit hook copies the staged image to `/tmp/sysupgrade.img`, removes the staging directory, and validates the RAM copy.
4. If validation succeeds, the hook calls `/sbin/sysupgrade -v` with the saved flags and image.

Help, backup, restore, and test operations are passed directly to the standard sysupgrade command.

## Build and install

Place this repository in an OpenWrt build tree under `package/early-sysupgrade`, then select `Utilities → early-sysupgrade` in `make menuconfig` and build the firmware. To build the package alone from the OpenWrt tree, run

```sh
make package/early-sysupgrade/compile V=s
```

Install the resulting package using the package manager for your OpenWrt release, or include it in the firmware image. Ensure `/sbin/sysupgrade` remains available and that the `sysupgrade` command you invoke resolves to the wrapper. Check with

```sh
command -v sysupgrade
ls -l /usr/sbin/sysupgrade /sbin/sysupgrade
```

If command lookup selects the standard command, invoke `/usr/sbin/sysupgrade` explicitly to use staging.

## Usage

On the router, with a compatible firmware image already present:

```sh
# Test the image without rebooting
/usr/sbin/sysupgrade -T /tmp/firmware.bin

# Stage the image and reboot to flash it
/usr/sbin/sysupgrade /tmp/firmware.bin
```

Options such as `-n` can be supplied to the wrapper and are saved for the preinit invocation. The wrapper collects arguments beginning with `-` as flags and treats the last other argument as the image path. Options that take separate values are therefore not reliably supported.

## Requirements and precautions

- The device must have a writable, persistent `/overlay` accessible when the preinit hook runs, with enough free space for the image.
- RAM must accommodate the image in `/tmp` during preinit.
- The firmware and device must support standard OpenWrt sysupgrade. Flashing can erase data or render a device unbootable. Back up configuration and verify the image and recovery procedure first.
- The hook removes staged files before the second validation to avoid repeated boot attempts. If copying fails, the staged files remain for a subsequent boot. If validation fails after copying, the hook removes the RAM image and returns without flashing.

## Files

- `Makefile` defines the OpenWrt package and installation paths.
- `files/sysupgrade` implements the staging wrapper.
- `files/85_early_sysupgrade` registers the preinit hook.
