#!/usr/bin/env bash
set -euo pipefail

scene_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
edition="${1:-harmonic}"
if [[ $# -gt 0 ]]; then
    shift
fi

case "$edition" in
    harmonic)
        export GZ_SIM_RESOURCE_PATH="$scene_dir/models:$scene_dir/worlds${GZ_SIM_RESOURCE_PATH:+:$GZ_SIM_RESOURCE_PATH}"
        exec gz sim "$scene_dir/worlds/mair_net.sdf" "$@"
        ;;
    classic)
        export GAZEBO_MODEL_PATH="$scene_dir/models${GAZEBO_MODEL_PATH:+:$GAZEBO_MODEL_PATH}"
        exec gazebo "$scene_dir/worlds/mair_net.world" "$@"
        ;;
    *)
        echo "Usage: $0 [harmonic|classic] [Gazebo arguments...]" >&2
        exit 2
        ;;
esac
