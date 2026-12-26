#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import os
import sys
from pathlib import Path

os.chdir(Path(__file__).resolve().parent)
os.execv('./extract-files.py', ['./extract-files.py', '--regenerate_makefiles', *sys.argv[1:]])
