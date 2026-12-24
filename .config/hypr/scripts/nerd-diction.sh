#!/usr/bin/env bash

DICTATION="$HOME/.config/nerd-dictation/"
COOKIE="/tmp/nerd-dictation-cookie"

if [ -f "$COOKIE" ]; then
    "$DICTATION" end --cookie "$COOKIE"
else
    "$DICTATION" begin --simulate-input-tool WTYPE --cookie "$COOKIE"
fi
