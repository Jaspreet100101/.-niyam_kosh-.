#!/bin/bash

if systemd-inhibit --list --no-pager --no-legend |
    grep -qF "Don't Sleep toggle enabled"; then
    exit 1
fi

exit 0
