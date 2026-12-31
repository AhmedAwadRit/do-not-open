#!/bin/bash
# The views of the old pictures in today's game, at High: bash tools/gallery.sh ; then python tools/gallery.py
cd "$(dirname "$0")/.."
SHOT_SIZE=1600x935 bash tools/shot.sh gallery size=1600x935 q=2 wait=3 shot=menu start wait=3 place=0,1.05,0,-0.12 wait=1.5 shot=room_console place=-0.35,0.05,2.95,-0.02 wait=1.5 shot=door place=0.75,0.30,1.62,-0.02 wait=1.5 shot=west \
	place=0.15,-0.15,-1.40,0.04 wait=1.5 shot=vending_wide focus=vending wait=2 shot=vending place=0,-0.45,0,0.02 wait=1.5 shot=monitor focus=terminal wait=2 shot=terminal
