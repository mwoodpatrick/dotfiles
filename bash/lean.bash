function lean_update {
    (
        local project=${1:-my_lean_project}
        echo "Updating project: $project"
        set -e # Exit immediately on error
        nix-switch
        echo "==> Active Lake version:"
        lake --version
        # Navigate to project
        cd $GIT_ROOT/$project || return 1
        echo -n "==> Previous toolchain: "
        cat lean-toolchain
        echo "==> Fetching latest toolchain from Mathlib master..."
        curl -s -o lean-toolchain https://raw.githubusercontent.com/leanprover-community/mathlib4/master/lean-toolchain
        NEW_TOOLCHAIN=$(tr -d ' \r\n' <lean-toolchain)
        echo "==> Updated toolchain: $NEW_TOOLCHAIN"
        # Extract clean tag (e.g., 'v4.35.0-rc4' from 'leanprover/lean4:v4.35.0-rc4')
        VERSO_TAG="${NEW_TOOLCHAIN#*:}"
        # Auto-update Verso's rev in lakefile.toml if present
        if [ -f "lakefile.toml" ]; then
            echo "==> Syncing Verso rev to '$VERSO_TAG' in lakefile.toml..."
            sed -i -E "/name = [\"']verso[\"']/,/rev =/ s/rev = \".*\"/rev = \"${VERSO_TAG}\"/" lakefile.toml
        fi
        # Clean old manifests, build directories, and stale branch refs
        echo "==> Cleaning stale package caches and manifests..."
        rm -rf lake-manifest.json .lake/packages/verso .lake/packages/subverso .lake/build

        # Export NixOS SSL bundle for Lake / curl downloads
        export SSL_CERT_FILE="/etc/ssl/certs/ca-bundle.crt"

        echo "==> Resolving dependencies..."
        lake update

        echo "==> Fetching precompiled Mathlib olean caches..."
        lake exe cache get

        echo "==> Building project..."
        lake build

        set +e
        echo "==> Update complete!"
    )
}

_lake_completions() {
  local cur prev words cword
  if declare -F _init_completion >/dev/null 2>&1; then
    _init_completion || return
  else
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
  fi

  local subcommands="
    new init build check clean update exe run env test lint
    query script serve upload translate-config help
  "

  # Complete top-level subcommands
  if [[ "$COMP_CWORD" -eq 1 ]]; then
    COMPREPLY=( $(compgen -W "$subcommands" -- "$cur") )
    return
  fi

  case "$prev" in
    -f|--file)
      COMPREPLY=( $(compgen -f -- "$cur") )
      return
      ;;
    -d|--dir)
      COMPREPLY=( $(compgen -d -- "$cur") )
      return
      ;;
    env)
      COMPREPLY=( $(compgen -c -- "$cur") )
      return
      ;;
    build|check|exe|run)
      # Pull target names from lakefile.toml if present in the current directory
      local targets=""
      if [[ -f lakefile.toml ]]; then
        targets=$(awk -F'"' '/^[[:space:]]*name[[:space:]]*=/ { print $2 }' lakefile.toml)
      elif [[ -f lakefile.lean ]]; then
        targets=$(awk '/^(lean_lib|lean_exe|target)[[:space:]]+/ { gsub(/«|»|"/,"",$2); print $2 }' lakefile.lean)
      fi
      COMPREPLY=( $(compgen -W "$targets" -- "$cur") )
      return
      ;;
    clean)
      COMPREPLY=( $(compgen -W "--all" -- "$cur") )
      return
      ;;
  esac

  # Fallback: common flags or files
  if [[ "$cur" == -* ]]; then
    COMPREPLY=( $(compgen -W "-v --verbose -q --quiet -f --file -d --dir -h --help --version --no-build --rehash -R -K" -- "$cur") )
  else
    COMPREPLY=( $(compgen -f -- "$cur") )
  fi
}

complete -F _lake_completions lake
