#!/usr/bin/env bash
# Native equivalent of the upstream Flatpak launcher and environment.
export LC_NUMERIC=C
export SERVER_PATH=/usr/lib/stremio/server.js
export GSK_RENDERER="${GSK_RENDERER:-opengl}"
exec /usr/lib/stremio/stremio "$@"
