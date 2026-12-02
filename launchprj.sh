# Project Launcher
# launchprj function script launch project directory, checks git status and activating project virtual entertainment.
# User is able to manage project path registry file that stores project name alongside absolute path. This makes project access simple since, user only enters registered project name for access.

launchprj () {

    # Configuration
    local project_file="$HOME/.config/launcherprj/projects.conf"

    # Function options and arguments
    local project_path=""
    local project_name=""
    local new_path=""
    local new_name=""
    local path=""
    local name=""
    local confirm=""

    # Reset option processing for every function call
    local OPTIND=1

    # Utility func
        # Display help function
    show_help() {
        cat <<EOF
Usage: launcherprj [OPTIONS] [PROJECT]

Options:
  -d PATH    Open project using a directory path
  -h         Display this help message

Project regestry:
  --add NEW_NAME NEW_PATH    Add project name and path to regestry file. Create regestry file if does not exists.

  --list    List all registered project.

  --remove NAME    Deletes selected project from registry.

  --clear    Deletes all registered projects

Examples:
  launcherprj adviceAPI
  launcherprj -d /path/to/project
EOF
    }
        # Check if registry file exists
    check_registry_exists () {

        if [[ ! -f "$project_file" ]]; then
            echo "Error: Project registry not found. Use -h for help." >&2
            return 1
        fi
    }

        # Virtual environment activater
    activate_project_venv() {

        local venv_path=""
        local manager=""
        local dir=""
        local uv_env=""

        # Deactivate previously active Python virtual environment
        if [[ -n "${VIRTUAL_ENV:-}" ]] && declare -F deactivate >/dev/null; then
            deactivate
        fi

        # -------------------------------------------------------
        # Detect uv project
        if [[ -f "uv.lock" && -f "pyproject.toml" ]]; then

            manager="uv"

            # Use custom uv environment path if configured
            uv_env="${UV_PROJECT_ENVIRONMENT:-.venv}"

            # Resolve relative paths against project directory
            if [[ "$uv_env" != /* ]]; then
                uv_env="$PWD/$uv_env"
            fi

            venv_path="$uv_env"

            if [[ ! -f "$venv_path/bin/activate" ]]; then
                echo "uv project detected, but its virtual environment was not found."
                echo "Run 'uv sync' to create or synchronize the environment."
                return 0
            fi

        # -------------------------------------------------------
        # Detect Pipenv project
        elif [[ -f "Pipfile" ]]; then

            manager="pipenv"

            # Check whether Pipenv is installed
            if ! command -v pipenv >/dev/null 2>&1; then
                echo "Pipfile detected, but Pipenv is not installed." >&2
                return 0
            fi

            # Retrieve the project's virtual environment path
            venv_path=$(PIPENV_IGNORE_VIRTUALENVS=1 pipenv --venv 2>/dev/null) || {
                echo "Pipenv project detected, but no virtual environment was found."
                echo "Run 'pipenv install' to create the environment."
                return 0
            }

            if [[ ! -f "$venv_path/bin/activate" ]]; then
                echo "Error: Pipenv returned an invalid virtual environment path." >&2
                return 1
            fi

        # -------------------------------------------------------
        # Detect standard Python virtual environment
        else

            for dir in .venv venv env; do

                if [[ -f "$dir/bin/activate" ]]; then
                    venv_path="$dir"
                    manager="venv"
                    break
                fi

            done

            if [[ -z "$venv_path" ]]; then
                echo "No Python virtual environment found."
                return 0
            fi

        fi

        # -------------------------------------------------------
        # Activate detected environment
        if source "$venv_path/bin/activate"; then
            echo "Virtual environment activated successfully."
            echo "Manager: $manager"
            echo "Environment: $venv_path"
        else
            echo "Error: Could not activate virtual environment." >&2
            return 1
        fi
    }



    # Create registry directory and file if necessary
    if [[ ! -f "$project_file" ]]; then

        mkdir -p "$(dirname "$project_file")" || return 1
        touch "$project_file" || return 1
    fi

# ===============================================================
    # Register a new project
    if [[ "${1:-}" == "--add" ]]; then

        # Check required arguments
        if [[ $# -ne 3 ]]; then
            echo "Usage: prjlauncher --add PROJECT_NAME PROJECT_PATH" >&2
            return 1
        fi

        new_name="$2"
        new_path="$3"

        # Prevent invalid registry separators
        if [[ "$new_name" == *"|"* || "$new_path" == *"|"* ]]; then
            echo "Error: Project name and path cannot contain |" >&2
            return 1
        fi

        # Check whether the directory exists
        if [[ ! -d "$new_path" ]]; then
            echo "Error: Directory does not exist: $new_path" >&2
            return 1
        fi

        # Convert path to an absolute path
        new_path="$(cd -- "$new_path" 2>/dev/null && pwd -P)" || return 1

        # Create registry directory and file if necessary
        mkdir -p "$(dirname "$project_file")" || return 1
        touch "$project_file" || return 1

        # Check for duplicate project names
        while IFS='|' read -r name path || [[ -n "$name$path" ]]; do

            if [[ "$name" == "$new_name" ]]; then
                echo "Error: Project already registered: $new_name" >&2
                return 1
            fi

        done < "$project_file"

        # Save project to registry
        printf '%s|%s\n' "$new_name" "$new_path" >> "$project_file" || return 1

        echo "Project registered successfully: $new_name"
        return 0
    fi

# ===============================================================
    # List registered projects
    if [[ "${1:-}" == "--list" ]]; then

        check_registry_exists || return 1

        local total_count=0

        echo "Registered projects:"

        # Read registry file
        while IFS='|' read -r name path || [[ -n "$name$path" ]]; do

            # Skip empty entries
            [[ -z "$name$path" ]] && continue

            ((total_count += 1))

            printf "%-20s %s\n" "$name" "$path"

        done < "$project_file"

        if (( total_count == 0 )); then
            echo "Is empty"
            return 0
        fi

        echo
        echo "Total: $total_count"

        return 0
    fi

# ===============================================================
    # Remove registered project
    if [[ "${1:-}" == "--remove" ]]; then

        local remove_name="${2:-}"
        local temp_file
        local found=false
        local line

        check_registry_exists || return 1

        # Validate project name
        if [[ -z "$remove_name" ]]; then
            echo "Error: --remove requires a project name." >&2
            return 1
        fi

        # Create temporary file
        temp_file=$(mktemp "${project_file}.XXXXXX") || {
            echo "Error: Could not create temporary file." >&2
            return 1
        }

        # Copy all entries except the matching project
        while IFS= read -r line || [[ -n "$line" ]]; do

            # Extract project name
            local name="${line%%|*}"

            if [[ "$name" == "$remove_name" && "$found" == false ]]; then
                found=true
                continue
            fi

            printf '%s\n' "$line" >> "$temp_file"

        done < "$project_file"

        # Check whether project was found
        if [[ "$found" == false ]]; then
            rm -f -- "$temp_file"
            echo "Error: Unknown project: $remove_name" >&2
            return 1
        fi

        while [[ -z "$confirm" ]]; do
            read -r -p "Are you sure you want to remove - $remove_name? (Y/N): " confirm

            case "$confirm" in

                [Yy])
                    break
                    ;;

                [Nn])
                    rm -f -- "$temp_file"
                    echo "Operation cancelled."
                    return 0
                    ;;

                *)
                    echo "Invalid option. Please enter Y or N"
                    confirm=""
                    ;;

            esac

        done

        # Replace original registry
        if ! mv -- "$temp_file" "$project_file"; then
            rm -f -- "$temp_file"
            echo "Error: Could not update project registry." >&2
            return 1
        fi

        echo "Successfully removed project: $remove_name"
        return 0
    fi

# ===============================================================
    # Clear project registry
    if [[ "${1:-}" == "--clear" ]]; then

        check_registry_exists || return 1

        # Confirm action
        read -r -p "Are you sure you want to clear the registry? (y/N): " confirm

        case "$confirm" in
            [yY]|[yY][eE][sS])
                if ! : > "$project_file"; then
                    echo "Error: Could not clear registry." >&2
                    return 1
                fi

                echo "Project registry cleared successfully."
                ;;
            *)
                echo "Operation cancelled."
                ;;
        esac

        return 0
    fi

# ===============================================================
    # Process options
    while getopts ":d:h" option; do
        case "$option" in
            d)
                project_path="$OPTARG"
                ;;
            h)
                show_help
                return 0
                ;;
            :)
                echo "Error: -$OPTARG requires an argument." >&2
                return 1
                ;;
            \?)
                echo "Error: Invalid option -$OPTARG" >&2
                show_help
                return 1
                ;;
        esac
    done

    # Remove processed options
    shift $((OPTIND - 1))

# ===============================================================
    # Resolve project path from registry
    if [[ -z "$project_path" ]]; then

        project_name="${1:-}"

        check_registry_exists || return 1

        if [[ -z "$project_name" ]]; then
            read -r -p "Enter project name: " project_name || return 1
        fi

        # Read registry file
        while IFS='|' read -r name path || [[ -n "$name$path" ]]; do

            if [[ "$name" == "$project_name" ]]; then
                project_path="$path"
                break
            fi

        done < "$project_file"

   #2     # Check if project was found
        if [[ -z "$project_path" ]]; then
            echo "Error: Unknown project: $project_name" >&2
            return 1
        fi

    fi

# ===============================================================
    # Validate project directory
    if [[ ! -d "$project_path" ]]; then
        echo "Error: Directory does not exist: $project_path" >&2
        return 1
    fi


    # Change current directory
    cd -- "$project_path" || return 1

    echo "Current location: $PWD"

    # Activate project virtual environment
    activate_project_venv || return 1

    # Check Git status
    echo "--------- Checking Git status ----------"

    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git status
    else
        echo "Not a Git repository."
    fi

}
