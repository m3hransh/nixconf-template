#!/usr/bin/env bash

if pgrep -x hyprsunset >/dev/null; then
    printf '{"text":"󰖔","tooltip":"Night light on · Click to turn off","class":"on"}\n'
else
    printf '{"text":"󰖙","tooltip":"Night light off · Click to turn on","class":"off"}\n'
fi
