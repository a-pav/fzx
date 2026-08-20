# Shell drop-in for fzx

text() {
	cat << EOF
<details>
	<summary>Click</summary>
	whatever
</details>
EOF
}

step_in() {
	sleep 0.1
	xdotool key Up End ctrl+shift+Left
}
