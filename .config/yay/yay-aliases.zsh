#!/usr/bin/env zsh

pm() {
	case "$1" in
	i)
		shift
		command yay -S "$@"
		;;
	rm)
		shift
		command yay -Rns "$@"
		;;
	up)
		shift
		local qt_before=$(pacman -Q qt6-base 2>/dev/null)
		command yay -Syu "$@" || return
		if command -v quickshell >/dev/null && ! quickshell --private-check-compat >/dev/null 2>&1; then
			print -P "%F{yellow}quickshell ABI broken by Qt update — rebuilding%f"
			command yay -S --rebuild --noconfirm quickshell-git
		fi
		# Qt ignores platform theme plugins built for another Qt version (icons fall back to pink squares)
		if [[ "$(pacman -Q qt6-base 2>/dev/null)" != "$qt_before" ]]; then
			print -P "%F{yellow}Qt changed — rebuilding qtengine%f"
			command yay -S --rebuild --noconfirm qtengine
		fi
		print -P "%F{yellow}rebuilding caelestia-shell fork%f"
		(
			cd "$HOME/repos/caelestia-shell" &&
				cmake --build build &&
				sudo cmake --install build
		) || { print -P "%F{red}caelestia-shell build failed — shell not restarted%f"; return 1; }
		qs -c caelestia kill >/dev/null 2>&1
		qs -c caelestia -n -d
		;;
	chk)
		shift
		command checkupdates && yay -Qua
		;;
	cln)
		shift
		command yay -Qdtq | ifne yay -Rns -
		;;
	fnd)
		shift
		command yay -Ss "$@"
		;;
	ls)
		shift
		command yay -Qe
		;;
	help)
		echo "yay aliases:"
		echo "  i       : install packages"
		echo "  rm      : remove packages"
		echo "  up      : update system, rebuild quickshell/qtengine if Qt broke them, rebuild caelestia fork"
		echo "  chk     : list available updates"
		echo "  cln     : remove orphaned packages"
		echo "  fnd     : search packages"
		echo "  ls      : list installed packages"
		echo "fallback to regular yay otherwise"
		;;
	*)
		command yay "$@"
		;;
	esac
}
