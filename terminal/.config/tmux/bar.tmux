#!/usr/bin/env bash

set -g mode-style "fg=${fg},bg=${bg_highlight}"

set -g message-style "fg=${fg},bg=${bg}"
set -g message-command-style "fg=${fg},bg=${bg}"

set -g pane-border-style "fg=${bg}"
set -g pane-active-border-style "fg=${fg}"

set -g status "on"
set -g status-justify "left"


set -g status-left-length "100"
set -g status-right-length "100"

set -g status-left-style NONE
set -g status-right-style NONE

set -g status-left "#[fg=${fg_dark},bg=${bg_highlight},bold] #{?@session_notify,[𝜏] ,}#{=/20/…:session_name} "
set -g status-right "#(git -C #{q:pane_current_path} branch --show-current 2>/dev/null) #[fg=${fg_dark},bg=${bg_highlight},bold] λ "
set -g status-style "fg=${fg},bg=default"


setw -g window-status-style "NONE,fg=${fg},bg=${bg},nobold,nounderscore,noitalics"
setw -g window-status-current-style "NONE,fg=${fg_dark},bg=${bg_highlight},bold,nounderscore,noitalics"
setw -g window-status-activity-style "underscore,fg=${fg_dark},bg=${bg_dark}"

setw -g window-status-separator ""
setw -g window-status-format "#[default] #{?@notify,[𝜏] ,}#I:#W "
setw -g window-status-current-format " #{?@notify,[𝜏] ,}#I:#W "

