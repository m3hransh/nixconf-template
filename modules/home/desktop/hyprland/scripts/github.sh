#!/usr/bin/env bash

if ! notifications=$(timeout 10s gh api notifications --paginate --slurp 2>/dev/null); then
    exit 0
fi

jq -c 'add | length | select(. > 0) |
    {text: tostring, tooltip: "\(.) unread GitHub notifications"}' <<< "$notifications"
