# Shell drop-in for fzx

text() {
	cat << FZX
# Shell drop-in for fzx

# Write your multiline string inside the cat, starting from column one.
# Otherwise, use echo or the command you want to get the text from.
text() {
	cat << EOF
^Start here... Substitutions like "\$(echo \$USER)" are also possible
EOF
}

# Write your xdotool command inside this function to step into the text after
# paste is done. Remember, step_in is called immediately after the text is pasted,
# so do the necessary sleep if needed.
step_in() {
	:
}
FZX
}

step_in() {
	sleep 0.5
	xdotool key Left key --repeat 9 Up
}
