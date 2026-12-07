#!/bin/sh
# Prints the pubspec asset lines for assets/content/ and each assets/exercises/<id>/ folder
# (Flutter does not include subfolders automatically). Paste the output under `assets:`.
echo "    - assets/content/"
for d in assets/exercises/*/; do echo "    - $d"; done
