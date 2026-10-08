#!/bin/bash
# run "$@" once no other blender/godot process is running (box rule: one Blender or Godot job at a time)
while pgrep -x blender >/dev/null || pgrep -x godot >/dev/null; do sleep 5; done
exec nice -n 15 "$@"
