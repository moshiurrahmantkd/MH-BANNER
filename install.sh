#!/data/data/com.termux/files/usr/bin/bash

# Install required packages silently
echo "Installing required packages (figlet, ruby, lolcat)..."
pkg update -y >/dev/null 2>&1
pkg install -y figlet ruby >/dev/null 2>&1
gem install lolcat >/dev/null 2>&1

clear

# Show MH BANNER header
seed=$(( (RANDOM % 250) + 1 ))
figlet -f standard "MH BANNER" | lolcat -f -S "$seed" 2>/dev/null || figlet -f standard "MH BANNER"
echo ""

# Ask for Banner Name
read -rp "Enter your banner name: " banner_name
if [ -z "$banner_name" ]; then
  banner_name="MH MOSHIUR"
fi

# Ask for PS1 Username
read -rp "Enter your user name: " user_name
if [ -z "$user_name" ]; then
  user_name="MH MOSHIUR"
fi

# Backup old .bashrc if it exists
if [ -f "$HOME/.bashrc" ]; then
  cp "$HOME/.bashrc" "$HOME/.bashrc.bak"
fi

# Generate new ~/.bashrc with user's banner & rainbow PS1
cat > "$HOME/.bashrc" << 'EOF'
clear

banner=$(figlet -f standard "__BANNER_NAME__")
lines=()
while IFS= read -r line; do
  lines+=("$line")
done <<< "$banner"

max_width=0
for line in "${lines[@]}"; do
  (( ${#line} > max_width )) && max_width=${#line}
done

credit_text="CREATED BY MH MOSHIUR"
credit_inner=" ${credit_text} "
remaining=$((max_width - ${#credit_inner}))
(( remaining < 4 )) && remaining=4
left_eq=$((remaining / 2))
right_eq=$((remaining - left_eq))

credit_line="$(printf '=%.0s' $(seq 1 "$left_eq"))${credit_inner}$(printf '=%.0s' $(seq 1 "$right_eq"))"
lines+=("$credit_line")

seed=$(( (RANDOM % 250) + 1 ))
total=${#lines[@]}
output=""

for ((i=0; i<total; i++)); do
  output+="${lines[$i]}"$'\n'
  colored=$(printf "%s" "$output" | lolcat -f -S "$seed" 2>/dev/null || printf "%s" "$output")
  printf "\033[H\033[J%s" "$colored"
  sleep 0.03
done

PS1='\[\e[1;38;5;196m\]┌\[\e[1;38;5;202m\]─\[\e[1;38;5;208m\]─\[\e[1;38;5;214m\][\[\e[1;38;5;220m\]__USER_NAME__\[\e[1;38;5;118m\]]\[\e[1;38;5;82m\]-\[\e[1;38;5;48m\][\[\e[1;38;5;51m\]\W\[\e[1;38;5;45m\]]\n\[\e[1;38;5;39m\]└\[\e[1;38;5;33m\]─\[\e[1;38;5;27m\]─\[\e[1;38;5;63m\]>\[\e[1;38;5;99m\]>\[\e[1;38;5;129m\]> \[\e[0m\]'
EOF

# Safely escape special characters and inject user inputs
safe_banner=$(printf '%s\n' "$banner_name" | sed 's/[&/\]/\\&/g')
safe_user=$(printf '%s\n' "$user_name" | sed 's/[&/\]/\\&/g')

sed -i "s|__BANNER_NAME__|${safe_banner}|g" "$HOME/.bashrc"
sed -i "s|__USER_NAME__|${safe_user}|g" "$HOME/.bashrc"

echo ""
echo "Setup complete!" | lolcat -f 2>/dev/null || echo "Setup complete!"
echo "Please type 'exit' and reopen Termux to see your new MH BANNER."
