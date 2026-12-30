"""Every sound in the game is made by the pipeline in art/audio/ (see docs/production/AUDIO_DIRECTION.md).
This is only the old way in:  python art/sounds.py [name ...]   hands the names to art/audio/build.py; without names it makes what is missing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); os.chdir(os.path.dirname(here))
sys.exit(subprocess.call(['bash', 'art/audio/py.sh', 'art/audio/build.py', *(sys.argv[1:] or ['new'])]))
