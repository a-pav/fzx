# Shell drop-in for fzx

text() {
	echo 'setTimeout(() => { debugger }, 4000)'
}

step_in() {
	sleep 0.1
	xdotool key -c Left
}
