#!/bin/bash

# Build the dump1090-fa and dump978-fa packages from a package tree prepared
# by sensible-build.sh.
#
# The dump1090 and dump978 source trees are cloned into the same package tree
# as piaware (piaware builds its faup1090/faup978 helper binaries from them),
# and each ships its own debian/ packaging. This script builds those packages
# and collects the results into the top-level directory, next to the piaware
# package.
#
# Run sensible-build.sh <dist> first to prepare the package tree.

set -e
TOP=`dirname $0`

usage() {
  echo "syntax: $0 <dist> [package-dir]" >&2
  echo "  e.g. $0 resolute" >&2
  echo "  package-dir is the tree prepared by sensible-build.sh (default: package-<dist>)" >&2
  exit 1
}

if [ $# -lt 1 ]
then
  usage
fi

dist="$1"

if [ -z "$2" ]
then
  PKGDIR=$TOP/package-$dist
else
  PKGDIR="$2"
fi

for receiver in dump1090 dump978
do
  if [ ! -d $PKGDIR/$receiver/debian ]
  then
    echo "error: no $receiver source tree in $PKGDIR; run sensible-build.sh $dist first" >&2
    exit 1
  fi
done

for receiver in dump1090 dump978
do
  echo "=== building $receiver ==="
  (cd $PKGDIR/$receiver && dpkg-buildpackage -b --no-sign)
done

# collect the built packages (and their companion files) into the top-level
# directory, next to the piaware package
shopt -s nullglob
for f in "$PKGDIR"/*.deb "$PKGDIR"/*.ddeb "$PKGDIR"/*.changes "$PKGDIR"/*.buildinfo
do
  mv -f "$f" "$TOP/"
  echo "built: $(basename $f)"
done
shopt -u nullglob

echo "Ok, receiver packages are ready in $TOP"