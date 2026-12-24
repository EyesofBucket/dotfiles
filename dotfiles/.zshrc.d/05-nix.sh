#!/bin/sh
if [ -d "/nix/var/nix/profiles/default/etc/profile.d/" ]; then
  for i in "/nix/var/nix/profiles/default/etc/profile.d/"*.sh; do
    if [ -r "$i" ]; then
      # shellcheck source=/dev/null
      . "$i"
    fi
  done
fi

