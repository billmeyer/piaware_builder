# Piaware Debian Package Builder

This handles assembling and building the piaware Debian package.

## Build targets

`sensible-build.sh` assembles a selfcontained package tree for a target distribution. Besides the Debian releases (`stretch`, `buster`, `bullseye`, `bookworm`, `trixie`), it also supports Ubuntu targets, which reuse the package tree of the closest supported Debian release and stamp the package version with a `~ubuntu<release>+` suffix:

| Target | Base | Version suffix |
|---|---|---|
| `jammy` (Ubuntu 22.04) | bullseye | `~ubuntu2204+` |
| `noble` (Ubuntu 24.04) | trixie | `~ubuntu2404+` |
| `resolute` (Ubuntu 26.04) | trixie | `~ubuntu2604+` |

For example, to build for Ubuntu 26.04 (Resolute):

```
./sensible-build.sh resolute
```

## Checking everything is up to date

Update piaware_builder/changelog if needed.

Check the clone_or_update calls in sensible-build.sh to check that it is
including the correct repositories / branches.

## Prepare the package tree

Run piaware_builder/sensible-build.sh. It will:

* create piaware_builder/package/, the package directory
* check out the various parts of piaware from git into package/
* copy some control files from piaware_builder/sensible/ to package/debian/
* copy the changelog from piaware_builder/changelog to package/debian/changelog

If you are going to be building on another machine, you can copy the
package directory there; it is selfcontained.

## Check build prerequisites

Ensure that your build machine has the build dependencies mentioned in
package/debian/control. Something like this:

```
sudo apt install build-essential git devscripts debhelper tcl8.6-dev \
  autoconf python3-dev python3-venv python3-setuptools libz-dev openssl \
  libboost-system-dev libboost-program-options-dev libboost-regex-dev \
  libboost-filesystem-dev patchelf
```

Additional packages are needed in order to build PiAware on Debian Trixie (and on the Ubuntu noble/resolute targets, which use the Trixie package tree):

```
sudo apt install python3-build python3-pyasyncore python3-filelock
```

If you use pdebuild it will do most of this for you.

Building the receiver packages (see "Receiver packages" below) additionally requires the SDR development libraries.

## Caveat about tcl-tls

The tcl-tls versions currently packaged by Debian include a bug that
can cause Piaware to hang indefinitely under some network conditions.
FlightAware provides rebuilt tcl-tls packages to work around this bug
for Raspbian systems that are using the FlightAware package repository,
and the Piaware package has a version dependency that requires at least
this rebuilt version.

For other systems where there is no prebuilt fixed package available,
you will need to build a fixed tcl-tls package yourself.
See https://github.com/flightaware/tcltls-rebuild for a suitable package.
The main change is to configure tcltls with `--enable-ssl-fastpath`

If you are running a version of Debian that includes packages newer than
those in Debian Buster, then the version constraint won't matter - but you
should still check that you have a package version that actually fixes
the problem!

The same applies to the Ubuntu targets: the `tcl-tls` package from the Ubuntu archives (1.8.0 on Ubuntu 26.04) satisfies the version constraint in the package control file, and FlightAware's `+fa1` rebuilds are not available for Ubuntu.

For background, see the upstream bug report at
https://core.tcl-lang.org/tcltls/tktview?name=6dd5588df6

## Build it

Change to the package directory on your build machine and build with a
debian package building tool of your choice:

```
dpkg-buildpackage -b --no-sign
```

or

```
debuild
```

or

```
pdebuild
```

etc.

## Receiver packages (dump1090-fa, dump978-fa)

The piaware package contains only the client and the `faup1090`/`faup978` conversion helpers. The receiver software itself (`dump1090-fa`, `dump978-fa`, and the `skyaware978` web interface) is packaged separately — it appears under `Suggests:` in the piaware control file and is not part of the piaware package build.

The `dump1090` and `dump978` source trees that `sensible-build.sh` clones into the package tree each carry their own `debian/` packaging. For the Ubuntu targets, `sensible-build.sh` applies the adjustments they need (version stamping like the piaware package, and — on resolute — replacing the `libncurses5-dev` build dependency, which no longer exists there, with `libncurses-dev`).

To build the receiver packages:

```
./build-receivers.sh resolute
```

This runs `dpkg-buildpackage` in `package-resolute/dump1090` and `package-resolute/dump978`, then collects the resulting `.deb` files into the top-level directory next to the piaware package.

In addition to the piaware build dependencies, the receiver packages need:

```
sudo apt install librtlsdr-dev libbladerf-dev libhackrf-dev liblimesuite-dev \
  libsoapysdr-dev libusb-1.0-0-dev pkg-config libncurses-dev
```

Note: the dump978-fa build is memory-hungry; on machines with less than about 4 GB of RAM you may need to add swap.

## Fixing problems

If the build fails and you need to make some changes to fix it, you can
directly edit the contents of the package directory and rebuild. Once
you're happy you should commit the changes to the main repositories and
rerun sensible-build.sh - it will update / re-checkout the clones in
package/

The repositories under package/ are deliberately checked out in detached-
HEAD mode, both for sensibleness of updates and to discourage you from
doing any major changes directly in there!
