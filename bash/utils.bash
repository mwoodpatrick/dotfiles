find_app_assets() {
  local query="$1"
  local data_dirs="${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
  local desktop=""

  # 1. Find the .desktop file in XDG precedence order
  IFS=':' read -ra dirs <<<"$data_dirs"
  for d in "${dirs[@]}"; do
    [ -d "$d/applications" ] || continue
    desktop=$(find -L "$d/applications" -iname "*${query}*.desktop" -print -quit 2>/dev/null)
    [ -n "$desktop" ] && break
  done

  if [ -z "$desktop" ]; then
    echo "No .desktop file found matching: $query" >&2
    return 1
  fi

  echo "Desktop: $desktop"

  # 2. Extract the Icon= value
  local icon
  icon=$(grep -m1 '^Icon=' "$desktop" | cut -d= -f2-)
  echo "Icon key: $icon"

  # 3. Resolve the icon file (if it's already an absolute path, print it; otherwise search icons/)
  if [[ "$icon" == /* ]]; then
    echo "Icon file: $icon"
  else
    for d in "${dirs[@]}"; do
      [ -d "$d/icons" ] || continue
      find -L "$d/icons" -type f \( -name "${icon}.png" -o -name "${icon}.svg" -o -name "${icon}.xpm" \) 2>/dev/null
    done | sort -u
  fi
}

create_icon() {
  local linux_icon_path="$1"
  local linux_icon_name=$(basename "$linux_icon_path")
  local WIN_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
  local windows_icon_name="${linux_icon_name}.ico"
  local windows_icon_path="/mnt/c/Users/$WIN_USER/Pictures/Icons/${windows_icon_name}"

  mkdir -p "/mnt/c/Users/$WIN_USER/Pictures/Icons"

  set -x
  magick "$linux_icon_path" -define icon:auto-resize=256,128,64,48,32,16 "$windows_icon_path"
  set +x

  local status=$?

  if [[ $status -eq 0 ]]; then
    echo "generated $windows_icon_path"
  else
    echo "Failed with exit code $status"
  fi
}
