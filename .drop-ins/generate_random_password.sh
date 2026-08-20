# Shell drop-in for fzx

text() {
	tr -dc 'A-Za-z0-9!@#$%^&*()_+-=' < /dev/urandom | head -c 24
}

step_in() {
	:
}
