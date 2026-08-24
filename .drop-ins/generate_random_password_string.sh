# Shell drop-in for fzx

text() {
	local length="${1:-24}" # default: 24
	tr -dc 'A-Za-z0-9!@#$%^&*()_+-=' < /dev/urandom | head -c "$length"
}

step_in() {
	:
}
