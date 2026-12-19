#!/bin/bash
# KonaClaw installer and updater for Apple Silicon Macs.
#
#   curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash
#
# Options (after `bash -s --` when piping from curl):
#   --update        update without questions; stops if already up to date
#   --pick-model    choose a different AI model
#   --uninstall     remove KonaClaw (asks before deleting your data)
#   --name NAME     what Kona should call you (--name "" to skip the question)
#   --model ID      the model to download, instead of choosing from a list
#   --yes           accept the recommended model without asking
#   --chrome-extension  also set up the KonaClaw Chrome extension (also works
#                   on an installed KonaClaw)
#   --no-open       don't open KonaClaw (or Finder) at the end
#
# What it does: checks this Mac, downloads the app (every piece is checked
# against a published SHA-256 checksum), swaps it into ~/Applications/KonaClaw.app
# in one step, then runs the app's own setup helper to download the AI model
# and create ~/KonaClaw. It never uses sudo and can always be run again.

set -euo pipefail

RAW_URL="${KC_INSTALL_RAW_URL:-https://raw.githubusercontent.com/dallals/kona-ai/main}"
RELEASE_URL="${KC_INSTALL_RELEASE_URL:-https://github.com/dallals/kona-ai/releases/download}"

# Oldest macOS the app runs on: the engine's MLX libraries need 26.2. Must
# match FRIEND_MIN_MACOS in scripts/friend-edition/bundle_steps.sh.
MIN_MACOS_MAJOR=26
MIN_MACOS_MINOR=2
GUARD_MSG="This Mac has a KonaClaw developer setup; the friend installer will not touch it."
NO_TTY_MSG="No terminal is available to ask questions. Run the installer from Terminal, or pass the answers as flags after 'bash -s --': --name \"Your Name\" (or --name \"\"), --model <id>, or --yes to accept the recommended model."
GiB=1073741824

# Only the stock macOS tools: a Homebrew/GNU tar, curl or shasum earlier on the
# user's PATH behaves differently (GNU tar unpacks AppleDouble ._ files into the
# bundle, which breaks its signature). KC_INSTALL_TEST_BIN is for tests only.
PATH="/usr/bin:/bin:/usr/sbin:/sbin"
if [ -n "${KC_INSTALL_TEST_BIN:-}" ]; then PATH="$KC_INSTALL_TEST_BIN:$PATH"; fi
export PATH
unset PYTHONHOME

say() { printf '%s\n' "$*"; }

# With --update (the in-app banner's Terminal window, after the app quit),
# "run the same command again" becomes "reopen KonaClaw and click Update again".
for_mode() {
	local m="$1" a="run the same command again" b="reopen KonaClaw and click Update again"
	if [ "${UPDATE:-0}" = 1 ]; then
		m=${m//$a/$b}
		a="Run the same command again" b="Reopen KonaClaw and click Update again"
		m=${m//$a/$b}
	fi
	printf '%s' "$m"
}

DIED=0
die() {
	DIED=1
	printf 'KonaClaw: %s\n' "$(for_mode "$*")" >&2
	exit 1
}

# What the installer is doing, and what is true about the Mac if an unexpected
# error stops it there; on_exit turns these into the final KonaClaw: line.
STEP="starting"
STEP_NOTE="Nothing on this Mac was changed; run the same command again."
step() {
	STEP="$1"
	STEP_NOTE="$2"
}
UNCHANGED="Your installed KonaClaw (if any) was not changed; run the same command again."

# Bytes as "12.3" (GB, 10^9, matching the model sizes the setup helper shows).
gb() { printf '%d.%d' $(($1 / 1000000000)) $((($1 % 1000000000) / 100000000)); }

usage() {
	cat <<'EOF'
KonaClaw installer

  curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash
  curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash -s -- [options]

Options:
  --update        update without questions; stops if already up to date
  --pick-model    choose a different AI model
  --uninstall     remove KonaClaw (asks before deleting your data)
  --name NAME     what Kona should call you (--name "" to skip the question)
  --model ID      the model to download, instead of choosing from a list
  --yes           accept the recommended model without asking
  --chrome-extension
                  also set up the KonaClaw Chrome extension (also works on an
                  installed KonaClaw)
  --no-open       don't open KonaClaw (or Finder) at the end
EOF
}

# ------------------------------------------------------------------ terminal

TTY_STATE=closed # closed | open | none

tty_usable() { (exec 3<"$TTY") 2>/dev/null; }

# ask "question" -> $ANSWER. Returns 1 when there is no terminal to ask.
ask() {
	ANSWER=""
	if [ "$TTY_STATE" = closed ]; then
		if tty_usable; then
			exec 3<"$TTY"
			TTY_STATE=open
		else
			TTY_STATE=none
		fi
	fi
	[ "$TTY_STATE" = open ] || return 1
	printf '%s ' "$1"
	IFS= read -r ANSWER <&3 || true # end of input counts as Return
	[ -t 3 ] || printf '\n'          # a terminal echoes the Return itself
	return 0
}

is_yes() {
	case "$1" in
	[yY] | [yY][eE][sS]) return 0 ;;
	*) return 1 ;;
	esac
}

# ------------------------------------------------------------------ app state

is_running() { pgrep -f "$APP/Contents/MacOS/KonaClaw" >/dev/null 2>&1; }

wait_for_quit() {
	is_running || return 0
	say "KonaClaw is open. Please quit it (in the menu bar: KonaClaw > Quit KonaClaw)."
	say "Waiting up to $WAIT_SECS seconds for it to close..."
	local waited=0 tries=0
	while is_running && [ "$waited" -lt "$WAIT_SECS" ]; do
		sleep 1
		waited=$((waited + 1))
	done
	if [ "$UPDATE" = 0 ]; then
		while is_running && [ "$tries" -lt 3 ] && ask "Please quit KonaClaw, then press Return."; do
			tries=$((tries + 1))
		done
	fi
	is_running || return 0
	die "KonaClaw is still open. Please quit KonaClaw, then run the same command again."
}

# A run that was killed mid-swap can leave the previous app parked next to the
# real one. Put it back if the app is missing; otherwise drop the leftovers.
recover_stale() {
	local d
	for d in "$APPS_DIR"/KonaClaw.app.old-*; do
		[ -d "$d" ] || continue
		if [ ! -e "$APP" ]; then
			mv "$d" "$APP" && say "Restored KonaClaw.app from an interrupted install."
		else
			rm -rf "$d"
		fi
	done
	for d in "$APPS_DIR"/.KonaClaw.app.new-*; do
		[ -e "$d" ] && rm -rf "$d"
	done
	return 0
}

# Kona's model from ~/.konaclaw.env ("" if none). Setup writes it last, so a
# non-empty value means setup finished. The file existing is not enough: the
# app seeds a few engine keys (no model) when it is opened before setup ran.
env_model() {
	[ -f "$ENV_FILE" ] || return 0
	local v
	v="$(sed -En 's/^[[:space:]]*(export[[:space:]]+)?KC_DEFAULT_MODEL[[:space:]]*=//p' "$ENV_FILE" 2>/dev/null | tail -n 1)" || v=""
	v="${v#"${v%%[![:space:]]*}"}"
	v="${v%"${v##*[![:space:]]}"}"
	case "$v" in
	\"*\") v="${v#\"}" && v="${v%\"}" ;;
	\'*\') v="${v#\'}" && v="${v%\'}" ;;
	esac
	printf '%s' "$v"
}

installed_version() {
	# A bundle without its Python is damaged: report no version so it is replaced.
	[ -x "$APP/Contents/Resources/supervisor-runtime/python/bin/python3.12" ] || return 0
	plutil -extract CFBundleShortVersionString raw -o - "$APP/Contents/Info.plist" 2>/dev/null || true
}

# ------------------------------------------------------------------ cleanup

SWAP_OLD=""  # the previous app, parked while the new one moves in
NEW_SIDE=""  # the new app, moved next to the old one before the swap
TMP_DIR=""

on_exit() {
	local rc=$?
	if [ -n "$SWAP_OLD" ] && [ -d "$SWAP_OLD" ]; then
		if [ -e "$APP" ]; then
			rm -rf "$SWAP_OLD"
		elif mv "$SWAP_OLD" "$APP"; then
			printf 'KonaClaw: Your previous KonaClaw.app is back in place.\n' >&2
		fi
	fi
	if [ -n "$NEW_SIDE" ]; then rm -rf "$NEW_SIDE"; fi
	if [ -n "$TMP_DIR" ]; then rm -rf "$TMP_DIR"; fi
	# An unexpected error (set -e) exits without die(): still say what happened.
	if [ "$rc" -ne 0 ] && [ "$DIED" = 0 ]; then
		printf 'KonaClaw: Something went wrong (step: %s). %s\n' "$STEP" "$(for_mode "$STEP_NOTE")" >&2
	fi
	# A failed --update: the app quit for it, so bring back the installed one.
	if [ "$rc" -ne 0 ] && [ "${UPDATE:-0}" = 1 ] && [ "${OPEN:-0}" = 1 ] &&
		[ "${UNINSTALL:-0}" = 0 ] && [ -d "${APP:-}" ]; then
		open "$APP" >/dev/null 2>&1 || true
	fi
	exit "$rc"
}

on_signal() {
	DIED=1
	printf '\nKonaClaw: Stopped. %s to pick up where it left off.\n' "$(for_mode "Run the same command again")" >&2
	exit 130
}

# ------------------------------------------------------------------ setup helper

# The app's bundled Python runs everything with logic (model choice, downloads,
# ~/KonaClaw, ~/.konaclaw.env). Its stdin is closed: questions go to the tty.
# PYTHONNOUSERSITE: packages the user pip-installed never shadow the bundle's.
friend_setup() {
	PYTHONPATH="$APP/Contents/Resources/supervisor-runtime/site-packages" PYTHONDONTWRITEBYTECODE=1 PYTHONNOUSERSITE=1 PYTHONPYCACHEPREFIX="$HOME/Library/Caches/KonaClaw/pycache" "$APP/Contents/Resources/supervisor-runtime/python/bin/python3.12" -c 'from kc_supervisor.friend_setup.cli import main; main()' "$@" </dev/null
}

# chrome_arg <the subcommand's --help text>: with --chrome-extension, pass it
# on when this app's setup helper knows it (an older one, 0.3.0, rejects it).
CHROME_OLD_MSG="This KonaClaw version can't set up the Chrome extension yet; run the install command again after updating."
CHROME_ARG=""
chrome_arg() {
	CHROME_ARG=""
	[ "$CHROME" = 1 ] || return 0
	case "$1" in
	*--chrome-extension*) CHROME_ARG=--chrome-extension ;;
	*) printf 'KonaClaw: %s\n' "$CHROME_OLD_MSG" >&2 ;;
	esac
}

run_step() { # run_step <subcommand> [args...]
	local rc=0
	friend_setup "$@" || rc=$?
	if [ "$rc" -ne 0 ]; then
		die "Setup did not finish. Fix the problem above, then run the same command again."
	fi
}

# ------------------------------------------------------------------ uninstall

do_uninstall() {
	step "uninstalling" "Some of KonaClaw may already be removed; run the same command again to finish uninstalling."
	recover_stale
	if [ -d "$APP" ]; then
		wait_for_quit
		rm -rf "$APP"
		say "Removed $APP."
	else
		say "KonaClaw.app is not installed."
	fi
	# Chrome keeps its own record of an unpacked extension.
	if [ -d "$DATA/chrome-extension" ]; then
		say "If you added the KonaClaw extension to Chrome, remove it there too: go to chrome://extensions and click Remove on KonaClaw."
	fi
	if [ ! -e "$DATA" ] && [ ! -e "$ENV_FILE" ]; then
		say "KonaClaw is uninstalled."
		return 0
	fi
	if ! ask "Delete your KonaClaw data (chats, memory, notebooks)? [y/N]"; then
		say "No terminal to ask, so your data in $DATA was kept."
		say "KonaClaw is uninstalled."
		return 0
	fi
	if ! is_yes "$ANSWER"; then
		say "Kept your data in $DATA and your settings in $ENV_FILE."
		say "KonaClaw is uninstalled."
		return 0
	fi
	local keep=0 kb
	if [ -d "$DATA/models" ]; then
		kb="$(du -sk "$DATA/models" 2>/dev/null | awk '{print $1}')" || kb=0
		case "$kb" in '' | *[!0-9]*) kb=0 ;; esac
		ask "Keep downloaded models ($(gb $((${kb:-0} * 1024))) GB) for a later reinstall? [Y/n]" || true
		case "$ANSWER" in
		[nN] | [nN][oO]) keep=0 ;;
		*) keep=1 ;;
		esac
	fi
	if [ "$keep" = 1 ]; then
		find "$DATA" -mindepth 1 -maxdepth 1 ! -name models -exec rm -rf {} +
		say "Deleted your KonaClaw data; kept the models in $DATA/models."
	else
		rm -rf "$DATA"
		say "Deleted $DATA."
	fi
	rm -f "$ENV_FILE"
	rm -rf "$CACHE_ROOT"
	"$SECURITY_BIN" delete-generic-password -s com.konaclaw.supervisor -a secrets-master-key >/dev/null 2>&1 || true
	say "KonaClaw is uninstalled."
}

# ------------------------------------------------------------------ main

main() {
	UPDATE=0
	PICK=0
	UNINSTALL=0
	NAME=""
	NAME_SET=0
	MODEL=""
	YES=0
	CHROME=0
	OPEN=1
	while [ $# -gt 0 ]; do
		case "$1" in
		--update) UPDATE=1 ;;
		--pick-model) PICK=1 ;;
		--uninstall) UNINSTALL=1 ;;
		--name)
			[ $# -ge 2 ] || die "--name needs a value, for example --name \"Ana\" (or --name \"\" to skip)."
			NAME="$2"
			NAME_SET=1
			shift
			;;
		--name=*)
			NAME="${1#--name=}"
			NAME_SET=1
			;;
		--model)
			[ $# -ge 2 ] && [ -n "$2" ] || die "--model needs a model id, for example --model <id>."
			MODEL="$2"
			shift
			;;
		--model=*)
			MODEL="${1#--model=}"
			[ -n "$MODEL" ] || die "--model needs a model id, for example --model <id>."
			;;
		--yes | -y) YES=1 ;;
		--chrome-extension) CHROME=1 ;;
		--no-open) OPEN=0 ;;
		-h | --help)
			usage
			exit 0
			;;
		*) die "Unknown option '$1'. Run with --help to see the options." ;;
		esac
		shift
	done

	[ -n "${HOME:-}" ] && [ -d "$HOME" ] || die "Your home folder could not be found (HOME is not set)."
	[ "$(id -u)" != 0 ] || die "Please don't run the installer with sudo; run it as yourself."

	TTY="${KC_INSTALL_TTY:-/dev/tty}"
	WAIT_SECS="${KC_INSTALL_WAIT_SECS:-60}"
	SECURITY_BIN="${KC_INSTALL_SECURITY_BIN:-/usr/bin/security}"
	APPS_DIR="$HOME/Applications"
	APP="$APPS_DIR/KonaClaw.app"
	DATA="$HOME/KonaClaw"
	ENV_FILE="$HOME/.konaclaw.env"
	CACHE_ROOT="$HOME/Library/Caches/KonaClaw"
	DL_ROOT="$CACHE_ROOT/install"

	# 1. Never touch a developer setup (checked before anything is created).
	if [ -e "$HOME/.konaclaw.app.json" ] || [ -e "$HOME/KonaClaw/.git" ]; then
		die "$GUARD_MSG"
	fi

	trap on_exit EXIT
	trap on_signal INT TERM HUP

	if [ "$UNINSTALL" = 1 ]; then
		do_uninstall
		return 0
	fi

	# 2. Preflight: Apple Silicon and macOS 26.2 or newer (the engine's MLX
	#    libraries are built for 26.2; kc-app/build.sh checks the bundle).
	step "checking this Mac" "$UNCHANGED"
	local arm macos major minor rest
	arm="${KC_INSTALL_FAKE_ARCH64:-$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)}"
	[ "$arm" = 1 ] || die "This Mac isn't supported: KonaClaw needs a Mac with Apple Silicon (M1 or newer)."
	macos="${KC_INSTALL_FAKE_MACOS:-$(sw_vers -productVersion 2>/dev/null || echo 0)}"
	major="${macos%%.*}"
	rest="${macos#"$major"}"
	rest="${rest#.}"
	minor="${rest%%.*}"
	case "$major" in '' | *[!0-9]*) major=0 ;; esac
	case "$minor" in '' | *[!0-9]*) minor=0 ;; esac
	if [ "$major" -lt "$MIN_MACOS_MAJOR" ] \
		|| { [ "$major" -eq "$MIN_MACOS_MAJOR" ] && [ "$minor" -lt "$MIN_MACOS_MINOR" ]; }; then
		die "This Mac isn't supported: KonaClaw needs macOS $MIN_MACOS_MAJOR.$MIN_MACOS_MINOR or newer, and this Mac has macOS $macos. Update macOS in System Settings > General > Software Update, then run this again."
	fi

	local set_up=0
	[ -n "$(env_model)" ] && set_up=1

	# Questions are asked later, after big downloads, so a missing terminal fails now.
	local need_tty=0
	if [ "$set_up" = 0 ]; then
		if [ "$YES" = 0 ] && { [ "$NAME_SET" = 0 ] || [ -z "$MODEL" ]; }; then need_tty=1; fi
	elif [ "$PICK" = 1 ] && [ "$YES" = 0 ] && [ -z "$MODEL" ]; then
		need_tty=1
	fi
	if [ "$need_tty" = 1 ] && ! tty_usable; then die "$NO_TTY_MSG"; fi

	local ram_gb memsize
	if [ -n "${KC_INSTALL_FAKE_RAM_GB:-}" ]; then
		ram_gb="${KC_INSTALL_FAKE_RAM_GB%%.*}"
	else
		memsize="$(sysctl -n hw.memsize 2>/dev/null || echo 0)"
		ram_gb=$((memsize / GiB))
	fi
	say "This Mac: Apple Silicon, macOS $macos, $ram_gb GB of memory."

	TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/konaclaw-install.XXXXXX")" ||
		die "Could not create a temporary folder. $UNCHANGED"
	recover_stale

	# 3. Which version is current?
	step "checking for the latest version" "$UNCHANGED"
	curl -fsSL --retry 3 -o "$TMP_DIR/latest.json" "$RAW_URL/latest.json" ||
		die "Could not reach the KonaClaw download server. Check your internet connection and try again."
	local version download_bytes installed_bytes
	version="$(plutil -extract version raw -o - "$TMP_DIR/latest.json" 2>/dev/null || true)"
	download_bytes="$(plutil -extract download_bytes raw -o - "$TMP_DIR/latest.json" 2>/dev/null || true)"
	installed_bytes="$(plutil -extract installed_bytes raw -o - "$TMP_DIR/latest.json" 2>/dev/null || true)"
	[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] &&
		[[ "$download_bytes" =~ ^[0-9]+$ ]] && [[ "$installed_bytes" =~ ^[0-9]+$ ]] ||
		die "The KonaClaw version file on the server is damaged. Try again later."

	# A model will be chosen from the list: check this Mac has the memory for one.
	if [ -z "$MODEL" ] && { [ "$set_up" = 0 ] || [ "$PICK" = 1 ]; }; then
		curl -fsSL --retry 3 -o "$TMP_DIR/catalog.json" "$RAW_URL/catalog.json" ||
			die "Could not download the model list. Check your internet connection and try again."
		local i=0 v min_ram=""
		while v="$(plutil -extract "models.$i.min_ram_gb" raw -o - "$TMP_DIR/catalog.json" 2>/dev/null)"; do
			v="${v%%.*}"
			case "$v" in
			'' | *[!0-9]*) ;;
			*) if [ -z "$min_ram" ] || [ "$v" -lt "$min_ram" ]; then min_ram="$v"; fi ;;
			esac
			i=$((i + 1))
			[ "$i" -lt 200 ] || break
		done
		if [ -n "$min_ram" ] && [ "$ram_gb" -lt "$min_ram" ]; then
			die "This Mac has $ram_gb GB of memory; KonaClaw's local models need at least $min_ram GB."
		fi
	fi

	local installed up_to_date=0
	installed="$(installed_version)"
	if [ "$installed" = "$version" ]; then
		# --update on a set-up install still runs the setup helper's update
		# (it downloads nothing once everything is there): "click Update again"
		# after a failed vision download must retry it, and the app is already
		# this version. --chrome-extension has work to do too.
		if [ "$UPDATE" = 1 ] && [ "$CHROME" = 0 ]; then
			up_to_date=1
			if [ "$set_up" = 0 ]; then
				say "KonaClaw is up to date."
				# The banner quit the app to run this: open it again.
				if [ "$OPEN" = 1 ]; then open "$APP" || say "Open KonaClaw from $APPS_DIR."; fi
				return 0
			fi
		else
			say "KonaClaw $version is already installed; checking your setup."
		fi
	else
		install_app "$version" "$download_bytes" "$installed_bytes" "$installed"
	fi

	# 11. Hand over to the app's setup helper.
	step "setting up KonaClaw" "KonaClaw is installed but its setup did not finish; run the same command again."
	local picker extra
	picker=(--catalog-url "$RAW_URL/catalog.json" --tty "$TTY")
	if [ -n "$MODEL" ]; then picker+=(--model "$MODEL"); fi
	if [ "$YES" = 1 ]; then picker+=(--yes); fi
	if [ -n "${KC_INSTALL_FAKE_RAM_GB:-}" ]; then picker+=(--ram-gb "$KC_INSTALL_FAKE_RAM_GB"); fi
	local common=(--app "$APP" --home "$DATA" --env-file "$ENV_FILE")
	# Finder opens at the Chrome extension's folder when the setup helper
	# printed its steps: this run passed --chrome-extension, or the folder is
	# new (a "y" to setup's question). An update only refreshes an existing one.
	local ext_dir="$DATA/chrome-extension" ext_new=0 open_ext=0
	[ -d "$ext_dir" ] || ext_new=1
	if [ "$set_up" = 1 ]; then
		# The catalog lets update add the vision model to an install that has
		# none. An older app's update (0.3.0) rejects these flags, and it is the
		# one that runs when this version isn't published yet: ask it first.
		local upd=() upd_help
		upd_help="$(friend_setup update --help 2>/dev/null || true)"
		case "$upd_help" in
		*--catalog-url*)
			upd=(--catalog-url "$RAW_URL/catalog.json")
			if [ -n "${KC_INSTALL_FAKE_RAM_GB:-}" ]; then upd+=(--ram-gb "$KC_INSTALL_FAKE_RAM_GB"); fi
			;;
		esac
		chrome_arg "$upd_help"
		if [ -n "$CHROME_ARG" ]; then upd+=("$CHROME_ARG"); fi
		run_step update "${common[@]}" ${upd[@]+"${upd[@]}"}
		if [ "$PICK" = 1 ]; then run_step pick-model "${common[@]}" "${picker[@]}"; fi
	else
		extra=()
		if [ "$NAME_SET" = 1 ]; then extra=(--name "$NAME"); fi
		if [ "$CHROME" = 1 ]; then
			chrome_arg "$(friend_setup setup --help 2>/dev/null || true)"
			if [ -n "$CHROME_ARG" ]; then extra+=("$CHROME_ARG"); fi
		fi
		run_step setup "${common[@]}" "${picker[@]}" ${extra[@]+"${extra[@]}"}
	fi
	if [ -d "$ext_dir" ] && { [ -n "$CHROME_ARG" ] || [ "$ext_new" = 1 ]; }; then open_ext=1; fi

	# 12. Open the app. Any download leftovers are no longer needed.
	step "finishing up" "KonaClaw is installed and set up; open it from $APPS_DIR."
	rm -rf "$DL_ROOT"
	if [ "$up_to_date" = 1 ]; then
		say "KonaClaw is up to date."
		# The banner quit the app to run this: open it again.
		if [ "$OPEN" = 1 ]; then open "$APP" || say "Open KonaClaw from $APPS_DIR."; fi
		return 0
	fi
	if [ "$OPEN" = 1 ]; then
		say "KonaClaw is ready. Opening it now (it's in the Applications folder inside your home folder)."
		open "$APP" || say "Open KonaClaw from $APPS_DIR."
		if [ "$open_ext" = 1 ]; then open "$ext_dir" || say "The Chrome extension's folder is $ext_dir."; fi
	else
		say "KonaClaw is ready: $APP"
	fi
}

# Steps 4-10: download, verify, unpack, check, swap the app into place.
install_app() {
	local version="$1" download_bytes="$2" installed_bytes="$3" installed="$4"
	local archive="KonaClaw-$version-macos-arm64.tar.gz"
	local dl="$DL_ROOT/v$version"
	local base="$RELEASE_URL/v$version"

	if [ -n "$installed" ]; then
		say "Updating KonaClaw $installed to $version (download: $(gb "$download_bytes") GB)."
	else
		say "Installing KonaClaw $version (download: $(gb "$download_bytes") GB, plus the AI model you choose)."
	fi

	local free free_kb need
	if [ -n "${KC_INSTALL_FAKE_FREE_GB:-}" ]; then
		free=$((${KC_INSTALL_FAKE_FREE_GB%%.*} * GiB))
	else
		free_kb="$(df -Pk "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')" || free_kb=""
		case "$free_kb" in
		'' | *[!0-9]*) die "Could not check the free disk space on this Mac. Run the same command again." ;;
		esac
		free=$((free_kb * 1024))
	fi
	need=$((download_bytes + installed_bytes + 2 * GiB))
	if [ "$free" -lt "$need" ]; then
		die "Not enough free disk space: installing KonaClaw needs $(gb "$need") GB free (before the AI model), and this Mac has $(gb "$free") GB. Free up some space, then run the same command again."
	fi

	# 4. The checksum list, then each part (resuming any partial part). A part
	# slower than 1 KB/s for a minute fails (curl 28); the next run resumes it.
	step "downloading KonaClaw" "$UNCHANGED"
	mkdir -p "$dl" ||
		die "Could not create the download folder $dl. Check that you have free disk space, then run the same command again."
	curl -fsSL --retry 3 -o "$dl/SHA256SUMS.tmp" "$base/SHA256SUMS" ||
		die "Could not download KonaClaw $version's checksum list. Check your internet connection and run the same command again."
	mv "$dl/SHA256SUMS.tmp" "$dl/SHA256SUMS"

	local sum name parts=""
	while read -r sum name; do
		name="${name#\*}"
		case "$name" in "$archive".part-[a-z][a-z]) ;; *) continue ;; esac
		[[ "$sum" =~ ^[0-9a-f]{64}$ ]] ||
			die "KonaClaw $version's checksum list is damaged. Run the same command again."
		parts="$parts$name
"
	done <"$dl/SHA256SUMS"
	parts="$(printf '%s' "$parts" | LC_ALL=C sort -u)"
	[ -n "$parts" ] || die "KonaClaw $version isn't fully published yet. Try again later."

	local count=0 n=0 rc f
	for name in $parts; do count=$((count + 1)); done
	for name in $parts; do
		n=$((n + 1))
		f="$dl/$name"
		if [ -f "$f" ] && part_ok "$dl" "$name"; then continue; fi
		say "Downloading KonaClaw, part $n of $count..."
		rc=0
		curl -fL --retry 3 --speed-limit 1024 --speed-time 60 -C - --progress-bar -o "$f" "$base/$name" || rc=$?
		case "$rc" in
		22 | 33 | 36) # the cached piece can't be resumed: start it over
			rm -f "$f"
			rc=0
			curl -fL --retry 3 --speed-limit 1024 --speed-time 60 --progress-bar -o "$f" "$base/$name" || rc=$?
			;;
		esac
		[ "$rc" = 0 ] ||
			die "Downloading KonaClaw failed (curl error $rc). Check your internet connection and run the same command again; it picks up where it left off."
		# 5. Verify; a bad part is deleted so the next run fetches it fresh.
		if ! part_ok "$dl" "$name"; then
			rm -f "$f"
			die "A download was corrupted; run the same command again."
		fi
	done

	# 6. Unpack.
	step "unpacking KonaClaw" "$UNCHANGED"
	say "Unpacking KonaClaw..."
	local stage="$dl/stage"
	rm -rf "$stage"
	mkdir -p "$stage"
	if ! (cd "$dl" && cat $parts) | tar -xzf - -C "$stage"; then
		rm -rf "$stage"
		die "Unpacking KonaClaw failed. Check that you have free disk space, then run the same command again."
	fi

	# 7. Check the unpacked app before it goes anywhere near ~/Applications.
	step "checking the download" "$UNCHANGED"
	local new="$stage/KonaClaw.app" bid ver
	if [ ! -d "$new" ]; then
		rm -rf "$dl"
		die "The KonaClaw $version download doesn't contain the app. Please tell whoever shared KonaClaw with you."
	fi
	if ! codesign --verify --deep --strict "$new" >/dev/null 2>&1; then
		rm -rf "$dl"
		die "The downloaded KonaClaw.app failed its signature check, so it was not installed. Please tell whoever shared KonaClaw with you."
	fi
	bid="$(plutil -extract CFBundleIdentifier raw -o - "$new/Contents/Info.plist" 2>/dev/null || true)"
	ver="$(plutil -extract CFBundleShortVersionString raw -o - "$new/Contents/Info.plist" 2>/dev/null || true)"
	if [ "$bid" != com.konaclaw.app ] || [ "$ver" != "$version" ]; then
		rm -rf "$dl"
		die "The downloaded app isn't KonaClaw $version, so it was not installed. Please tell whoever shared KonaClaw with you."
	fi

	# 8. The app must be closed before it is replaced.
	step "waiting for KonaClaw to quit" "$UNCHANGED"
	wait_for_quit

	# 9. Swap. The new app first moves next to the old one (same folder), so both
	# moves below are instant renames and KonaClaw.app is never half-written.
	step "replacing the app" "Your previous KonaClaw.app (if any) was kept; run the same command again."
	mkdir -p "$APPS_DIR" || die "Could not create $APPS_DIR. $UNCHANGED"
	NEW_SIDE="$APPS_DIR/.KonaClaw.app.new-$$"
	rm -rf "$NEW_SIDE"
	if ! mv "$new" "$NEW_SIDE"; then
		die "Could not move the new KonaClaw.app into $APPS_DIR. Check that you have free disk space, then run the same command again."
	fi
	if [ -e "$APP" ]; then
		SWAP_OLD="$APPS_DIR/KonaClaw.app.old-$$"
		mv "$APP" "$SWAP_OLD" ||
			die "Could not replace $APP. Quit KonaClaw if it is open, then run the same command again."
	fi
	if ! mv "$NEW_SIDE" "$APP"; then
		die "Could not put the new KonaClaw.app in place. Run the same command again."
	fi
	NEW_SIDE=""
	step "finishing the app install" "KonaClaw $version is installed but not set up yet; run the same command again."
	if [ -n "$SWAP_OLD" ]; then
		rm -rf "$SWAP_OLD"
		SWAP_OLD=""
	fi

	# 10. Downloaded files are not quarantined by curl, but clear it anyway.
	xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true
	rm -rf "$DL_ROOT"
	say "KonaClaw $version is in $APPS_DIR."
}

part_ok() { # part_ok <dir> <name>: its checksum matches SHA256SUMS
	local sum
	sum="$(awk -v n="$2" '$2 == n || $2 == "*" n { print $1; exit }' "$1/SHA256SUMS")"
	[ -n "$sum" ] || return 1
	printf '%s  %s\n' "$sum" "$2" | (cd "$1" && shasum -a 256 -c --status -) 2>/dev/null
}

main "$@"
