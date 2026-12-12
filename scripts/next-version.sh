#!/bin/sh
# Works out the next release from the Streamlink version and the last v* tag.
#
# Usage: scripts/next-version.sh PATH...
#
# PATHs are what goes into the image: nothing to release unless one of them
# changed since the last tag. The version is Streamlink's (requirements.txt):
# a new Streamlink is released as vX.Y.Z, any other change to the image as
# vX.Y.Z-N, N counting up from 1.
#
# Writes release=true|false, version (e.g. 8.6.3-1) and base (e.g. 8.6.3) to
# $GITHUB_OUTPUT, or to stdout when it is unset.
set -eu

out=${GITHUB_OUTPUT:-/dev/stdout}
base=$(sed -n 's/^streamlink==//p' requirements.txt)
if [ -z "$base" ]; then
	echo "No streamlink== pin in requirements.txt" >&2
	exit 1
fi
last=$(git describe --tags --abbrev=0 --match 'v[0-9]*' 2>/dev/null || true)

if [ -n "$last" ] && git diff --quiet "$last" HEAD -- "$@"; then
	echo "Nothing to release: no change to $* since $last" >&2
	echo "release=false" >>"$out"
	exit 0
fi

last_base=${last#v}
last_base=${last_base%%-*}
if [ "$last_base" = "$base" ]; then
	suffix=${last#"v$base"}
	suffix=${suffix#-}
	version=$base-$((${suffix:-0} + 1))
else
	version=$base
fi

echo "Releasing $version (last release: ${last:-none})" >&2
echo "release=true" >>"$out"
echo "version=$version" >>"$out"
echo "base=$base" >>"$out"
