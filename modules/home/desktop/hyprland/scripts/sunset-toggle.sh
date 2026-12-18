#!/usr/bin/env bash

if pgrep -x hyprsunset >/dev/null; then
    pkill -x hyprsunset
else
    uwsm app -- hyprsunset -t 4500 >/dev/null 2>&1 &
fi
