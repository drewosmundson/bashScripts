#!/bin/bash

SHELL_RC="$HOME/.bashrc"  # Change to ~/.zshrc if using zsh

help() {
    echo "Usage: ./exeToPATH [option] /path/to/exe"
    echo ""
    echo "Options:"
    echo "  help              List commands and their uses"
    echo "  -c, -check        Check if the executable is already in PATH"
    echo "  -i, -install      Add the executable's directory to PATH"
    echo "  -u, -uninstall    Remove the executable's directory from PATH"
}

check() {
    command -v "$1" &>/dev/null
    return $?
}

install() {
    local exe="$1"
    local exe_name
    exe_name=$(basename "$exe")
    local exe_dir
    exe_dir=$(dirname "$(realpath "$exe")")

    if check "$exe_name"; then
        echo "'$exe_name' is already in PATH."
        return 0
    fi

    echo "Adding '$exe_dir' to PATH in $SHELL_RC..."
    echo "" >> "$SHELL_RC"
    echo "# Added by exeToPATH for $exe_name" >> "$SHELL_RC"
    echo "export PATH=\"$exe_dir:\$PATH\"" >> "$SHELL_RC"
    export PATH="$exe_dir:$PATH"
    echo "Done. Run 'source $SHELL_RC' or open a new terminal for permanent effect."
}

uninstall() {
    local exe="$1"
    local exe_name
    exe_name=$(basename "$exe")
    local exe_dir
    exe_dir=$(dirname "$(realpath "$exe")")

    if ! check "$exe_name"; then
        echo "'$exe_name' is not in PATH. Nothing to uninstall."
        return 0
    fi

    echo "Removing '$exe_dir' from PATH in $SHELL_RC..."
    sed -i "/# Added by exeToPATH for $exe_name/d" "$SHELL_RC"
    sed -i "/export PATH=\"$exe_dir:\$PATH\"/d" "$SHELL_RC"
    echo "Done. Run 'source $SHELL_RC' or open a new terminal for permanent effect."
}

main() {
    if [ "$#" -lt 1 ]; then
        echo "Enter the path to the executable you would like to install in your PATH"
        echo "Usage: ./exeToPATH /path/to/your/exe [option]"
        echo "For a list of commands type: ./exeToPATH help"
        exit 0
    fi

    if [ "$1" = "help" ]; then
        help
        exit 0
    fi

    if [ ! -f "$1" ]; then
        echo "Error: '$1' not found."
        exit 1
    fi

    if [ ! -x "$1" ]; then
        echo "'$1' is not executable. Run: chmod +x $1"
        exit 1
    fi

    local exe="$1"
    local option="${2:--c}"  # default to -check

    case "$option" in
        -c|-check)
            if check "$(basename "$exe")"; then
                echo "'$(basename "$exe")' is in PATH."
            else
                echo "'$(basename "$exe")' is NOT in PATH."
            fi
            ;;
        -i|-install)
            install "$exe"
            ;;
        -u|-uninstall)
            uninstall "$exe"
            ;;
        *)
            echo "Unknown option: $option"
            help
            exit 1
            ;;
    esac
}

main "$@"
echo "Script exiting normally"
exit 0