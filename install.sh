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

# 1. Ask for Banner Name
read -rp "Enter your banner name: " banner_name
[ -z "$banner_name" ] && banner_name="MH MOSHIUR"

# 2. Ask for PS1 Username
read -rp "Enter your user name: " user_name
[ -z "$user_name" ] && user_name="MH MOSHIUR"

# 3. Ask for Login Credentials
echo ""
echo "--- Setup Login Lock ---" | lolcat -f 2>/dev/null || echo "--- Setup Login Lock ---"
read -rp "Set login username: " login_user
[ -z "$login_user" ] && login_user="admin"

read -rsp "Set login password: " login_pass
echo ""
[ -z "$login_pass" ] && login_pass="1234"

# Backup old .bashrc
if [ -f "$HOME/.bashrc" ]; then
  cp "$HOME/.bashrc" "$HOME/.bashrc.bak"
fi

# Save SHA-256 hash of password (safer than plain text)
pass_hash=$(printf "%s" "$login_pass" | sha256sum | awk '{print $1}')

# Create hidden login script (~/.mh_login.sh)
cat > "$HOME/.mh_login.sh" << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash

# Disable Ctrl+C / Ctrl+Z during login
trap '' INT TSTP

REQ_USER="__LOGIN_USER__"
REQ_HASH="__PASS_HASH__"

show_skull() {
  clear
  local seed=$(( (RANDOM % 250) + 1 ))
  cat << 'SKULL' | lolcat -f -S "$seed" 2>/dev/null || cat << 'SKULL'
        .-""""-.
       /        \
      /_        _\
     // \      / \\
     |\__\    /__/|
      \    ||    /
       \        /
        \  __  /
         '.__.'
          |  |
       ___|  |___
      /  /    \  \
     |__|      |__|
SKULL
  echo ""
  echo "       [ PLEASE LOGIN FIRST ]" | lolcat -f -S "$seed" 2>/dev/null || echo "       [ PLEASE LOGIN FIRST ]"
  echo ""
}

while true; do
  show_skull
  read -rp "  Username: " in_user
  read -rsp "  Password: " in_pass
  echo ""

  in_hash=$(printf "%s" "$in_pass" | sha256sum | awk '{print $1}')

  if [ "$in_user" = "$REQ_USER" ] && [ "$in_hash" = "$REQ_HASH" ]; then
    echo ""
    echo "  Login Successful!" | lolcat -f 2>/dev/null || echo "  Login Successful!"
    sleep 0.6
    break
  else
    echo ""
    echo -e "  \e[1;31mAccess Denied! Wrong username or password.\e[0m"
    sleep 1.2
  fi
done

# Restore normal Ctrl+C / Ctrl+Z after login
trap - INT TSTP
EOF

chmod +x "$HOME/.mh_login.sh"

# Safely inject login username and password hash
safe_login_user=$(printf '%s\n' "$login_user" | sed 's/[&/\]/\\&/g')
sed -i "s|__LOGIN_USER__|${safe_login_user}|g" "$HOME/.mh_login.sh"
sed -i "s|__PASS_HASH__|${pass_hash}|g" "$HOME/.mh_login.sh"

# Generate new ~/.bashrc that runs login first, then banner + PS1
cat > "$HOME/.bashrc" << 'EOF'
# Run Skull Login Gate first
if [ -f "$HOME/.mh_login.sh" ]; then
  source "$HOME/.mh_login.sh"
fi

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

# Safely inject banner name and PS1 username
safe_banner=$(printf '%s\n' "$banner_name" | sed 's/[&/\]/\\&/g')
safe_user=$(printf '%s\n' "$user_name" | sed 's/[&/\]/\\&/g')

sed -i "s|__BANNER_NAME__|${safe_banner}|g" "$HOME/.bashrc"
sed -i "s|__USER_NAME__|${safe_user}|g" "$HOME/.bashrc"

echo ""
echo "Setup complete!" | lolcat -f 2>/dev/null || echo "Setup complete!"
echo "Type 'exit' and reopen Termux to see your Skull Login + Banner."
