#!/usr/bin/env bash
# Shared helpers for the tools/ scripts. Source it; do not run it directly.
#
# Godot executable: $GODOT_PATH if set, otherwise the first line of tools/godot_path.txt.
# On Windows (Git Bash) point it at the *console* executable, e.g.
#   C:/Godot/Godot_v4.8-stable_win64_console.exe
# so that Godot's output reaches the terminal.

TOOLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$TOOLS_DIR/.." && pwd)"
EXPECTED_GODOT_VERSION="4.8.stable.official.6b1d9928d"

if [[ -z "${GODOT_PATH:-}" ]]; then
	if [[ ! -f "$TOOLS_DIR/godot_path.txt" ]]; then
		echo "ERRO: tools/godot_path.txt não existe e GODOT_PATH não está definido." >&2
		exit 2
	fi
	GODOT_PATH="$(head -n 1 "$TOOLS_DIR/godot_path.txt" | tr -d '\r')"
fi
GODOT="$GODOT_PATH"

if [[ ! -x "$GODOT" && ! -f "$GODOT" ]]; then
	echo "ERRO: Godot não encontrada em '$GODOT'." >&2
	echo "      Corrija tools/godot_path.txt (ou defina GODOT_PATH)." >&2
	if [[ "$(uname -s)" == "Linux" ]]; then
		echo "      Na nuvem/Linux: rode tools/install_godot_linux.sh" >&2
	fi
	exit 2
fi

# Refuses to run with any Godot other than the project's fixed version (CLAUDE.md section 4).
check_godot_version() {
	local version
	version="$("$GODOT" --headless --version 2>/dev/null | tr -d '\r' | tail -n 1)"
	if [[ "$version" != "$EXPECTED_GODOT_VERSION" ]]; then
		echo "ERRO: versão da Godot é '$version', esperada '$EXPECTED_GODOT_VERSION'." >&2
		exit 2
	fi
	echo "Godot $version ($GODOT)"
}

# Removes ANSI colour codes from Godot's output.
strip_ansi() {
	sed -E 's/\x1B\[[0-9;]*[A-Za-z]//g' | tr -d '\r'
}

# Scans a log for errors and for warnings not listed in tools/known_warnings.txt.
# Prints the offending lines and returns 1 if anything is found.
scan_log() {
	local log_file="$1"
	local problems=0
	local errors
	errors="$(grep -E 'ERROR|SCRIPT ERROR|Parse Error' "$log_file" || true)"
	if [[ -n "$errors" ]]; then
		echo "---- ERROS encontrados ----"
		echo "$errors"
		problems=1
	fi
	local warnings
	warnings="$(grep -E 'WARNING' "$log_file" || true)"
	if [[ -n "$warnings" ]]; then
		local unknown=""
		while IFS= read -r line; do
			local allowed=0
			while IFS= read -r known; do
				known="${known%$'\r'}"
				[[ -z "$known" || "$known" == \#* ]] && continue
				if [[ "$line" == *"$known"* ]]; then
					allowed=1
					break
				fi
			done < "$TOOLS_DIR/known_warnings.txt"
			if [[ $allowed -eq 0 ]]; then
				unknown+="$line"$'\n'
			fi
		done <<< "$warnings"
		if [[ -n "$unknown" ]]; then
			echo "---- AVISOS (WARNING) não aprovados ----"
			printf '%s' "$unknown"
			problems=1
		fi
	fi
	return $problems
}

# Runs Godot with the given arguments, appending clean output to a log file.
# Returns Godot's exit code. Uses `timeout` when available.
run_godot() {
	local log_file="$1"
	shift
	local limit="${GODOT_TIMEOUT:-600}"
	local code
	if command -v timeout >/dev/null 2>&1; then
		timeout "$limit" "$GODOT" "$@" 2>&1 | strip_ansi >> "$log_file"
		code=${PIPESTATUS[0]}
	else
		"$GODOT" "$@" 2>&1 | strip_ansi >> "$log_file"
		code=${PIPESTATUS[0]}
	fi
	return "$code"
}
