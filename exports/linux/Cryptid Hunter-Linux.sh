#!/bin/sh
printf '\033c\033]0;%s\a' Cryptid Hunter
base_path="$(dirname "$(realpath "$0")")"
"$base_path/Cryptid Hunter-Linux.x86_64" "$@"
