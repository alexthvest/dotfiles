box=dotfiles-dev
state="${XDG_DATA_HOME:-$HOME/.local/share}/dev"
projects="$HOME/Projects"
runtime="${XDG_RUNTIME_DIR:?}/dotfiles-dev"
mkdir -p "$state/home/Projects" "$projects"
install -d -m 700 "$runtime"

# Serialize the build and lifecycle only. Shells and Zed run concurrently.
exec 9>"$state/lock"
flock 9
rebuild=false
if [[ ${1:-} == rebuild ]]; then
  if (( $# != 1 )); then echo 'Usage: dev rebuild' >&2; exit 2; fi
  rebuild=true
fi

# The output link keeps the selected closure alive across Nix garbage collection.
if $rebuild || [[ ! -e $state/tools ]]; then
  nix build --out-link "$state/tools" "${DEV_FLAKE:-$HOME/dotfiles}#$package"
fi
tools=$(readlink -e "$state/tools")

# A new Wayland session can replace its socket while the container stays up.
# Only expose this socket, never the entire host runtime directory.
if [[ -n ${WAYLAND_DISPLAY:-} ]]; then
  socket=$WAYLAND_DISPLAY
  if [[ $socket != /* ]]; then socket="$XDG_RUNTIME_DIR/$socket"; fi
  if [[ ! $socket -ef $runtime/wayland-0 ]]; then
    ln -LfT "$socket" "$runtime/wayland-0"
  fi
fi

create_container() {
  local args=(
    --name "$box" --label "dotfiles.tools=$tools" --init --userns=keep-id
    --volume /nix/store:/nix/store:ro
    --volume "$state/home:$HOME" --volume "$projects:$projects"
    --volume "$runtime:/run/wayland:ro" --env XDG_RUNTIME_DIR=/run/dev
    --tmpfs "/run/dev:mode=0700,uid=$UID,gid=$(id -g)" --tmpfs /tmp:mode=1777
    --workdir "$projects" --env "HOME=$HOME" --env PATH=/bin --env SHELL=/bin/bash
    --env TERMINFO_DIRS=/share/terminfo --env LANG=C.UTF-8
    --env SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt
    --env XKB_CONFIG_ROOT=/share/X11/xkb --group-add keep-groups
  )
  if [[ -d /run/opengl-driver ]]; then
    args+=(
      --volume /run/opengl-driver:/run/opengl-driver:ro
      --env XDG_DATA_DIRS=/run/opengl-driver/share:/usr/share
      --env LD_LIBRARY_PATH=/run/opengl-driver/lib
    )
  fi
  local device
  for device in /dev/dri/renderD* /dev/dri/card* /dev/nvidia[0-9]* /dev/nvidiactl /dev/nvidia-modeset /dev/nvidia-uvm; do
    if [[ -c $device ]]; then args+=(--device "$device"); fi
  done
  # The writable overlay leaves the Nix-built root untouched.
  podman create "${args[@]}" --rootfs "$tools:O" /bin/sleep infinity >/dev/null
}

if podman container exists "$box"; then
  current=$(podman inspect --format '{{ index .Config.Labels "dotfiles.tools" }}' "$box")
  if [[ $current != /nix/store/*-dev-tools ]]; then
    echo "Refusing to replace unmanaged container $box." >&2
    exit 1
  fi
  if [[ $current != "$tools" ]]; then
    echo "Dev tools changed. Replacing $box and closing its sessions." >&2
    podman stop "$box" >/dev/null
    podman rm "$box" >/dev/null
    create_container
  fi
else
  status=$?
  if (( status != 1 )); then exit "$status"; fi
  create_container
fi
running=$(podman inspect --format '{{.State.Running}}' "$box")
if [[ $running != true ]]; then
  podman start "$box" >/dev/null
fi
flock -u 9
exec 9>&-

if $rebuild; then
  echo "$box is ready ($tools)"
  exit 0
fi

workdir="$projects"
if [[ $PWD == "$projects/"* ]]; then workdir="$PWD"; fi
args=(-i --workdir "$workdir" --env TERM)
if [[ -t 0 && -t 1 ]]; then args+=(-t); fi
if [[ -n ${WAYLAND_DISPLAY:-} ]]; then args+=(--env WAYLAND_DISPLAY=/run/wayland/wayland-0); fi
if (( $# == 0 )); then set -- /bin/bash -i; fi
exec podman exec "${args[@]}" "$box" "$@"
