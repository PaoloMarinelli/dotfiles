# ~/.config/zsh/prompt.zsh

# Prevent Python virtualenv from polluting the prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

FUNCNEST=100

# Inside a docker container the prompt starts with "<user>@<vehicle>" in the cooperation images
# (TYPE_VEHICLE_BASHRC), with "<user>@ros1" in the others. The ROS major version comes from
# ROS_VERSION, or (e.g. with plain `docker exec`) from ROS_DISTRO, or from /opt/ros/<distro>.
# Without ROS: "<user>@<hostname>". starship.toml shows it with [env_var.prompt_where].
if [[ -f /.dockerenv ]]; then
  _ros_distro=${ROS_DISTRO:-$(print -r -- /opt/ros/*(N:t) | cut -d' ' -f1)}
  case ${ROS_VERSION:-$_ros_distro} in
    1|kinetic|melodic|noetic) _ros_v=1 ;;
    2|?*)                     _ros_v=2 ;;
    *)                        _ros_v= ;;
  esac
  export PROMPT_WHERE="${USER:-$(id -un)}@${TYPE_VEHICLE_BASHRC:-${${_ros_v:+ros$_ros_v}:-$HOST}}"
  unset _ros_distro _ros_v
else
  unset PROMPT_WHERE
fi

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  # Same look without starship: [user@ros1] folder, then the arrow (red after an error)
  setopt PROMPT_SUBST
  PROMPT='%B%F{yellow}${PROMPT_WHERE:+$PROMPT_WHERE }%f%b%F{cyan}%~%f
%(?.%F{green}.%F{red})❯%f '
fi
