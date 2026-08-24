# Shell drop-in for fzx

text() {
	cat << EOF
\`\`\`${1}

\`\`\`
EOF
}

step_in() {
	sleep 0.1
	xdotool key -c Up
}
