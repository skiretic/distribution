#!/bin/bash

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2025 ROCKNIX (https://github.com/ROCKNIX)

source /etc/profile

set_kill set "daedalus"

# Panfrost offers desktop GL 3.1; the GL renderer refuses to start below 3.2
# ("System_Init failed"). It runs correctly with the version raised.
if [ -d /sys/module/panfrost ]; then
  export MESA_GL_VERSION_OVERRIDE=3.3COMPAT MESA_GLSL_VERSION_OVERRIDE=330
fi

cd /storage/.config/DaedalusX64/
/storage/.config/DaedalusX64/daedalus >/dev/null 2>&1
