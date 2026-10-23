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
		command yay -Syu "$@"
		if command -v quickshell >/dev/null && ! quickshell --private-check-compat >/dev/null 2>&1; then
			print -P "%F{yellow}quickshell ABI broken by Qt update — rebuilding%f"
			command yay -S --rebuild --noconfirm quickshell-git
		fi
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
		echo "  up      : update system and remove orphans"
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
