if [ -f /etc/omarchy.conf ]; then
  . /etc/omarchy.conf
fi
if [ -n "${OMARCHY_PATH:-}" ] && [ -r "${OMARCHY_PATH%/}/default/bash/env-bootstrap" ]; then
  . "${OMARCHY_PATH%/}/default/bash/env-bootstrap"
elif [ -r "$HOME/.local/share/omarchy/default/bash/env-bootstrap" ]; then
  . "$HOME/.local/share/omarchy/default/bash/env-bootstrap"
elif [ -r /usr/share/omarchy/default/bash/env-bootstrap ]; then
  . /usr/share/omarchy/default/bash/env-bootstrap
fi
