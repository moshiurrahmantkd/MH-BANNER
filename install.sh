#!/data/data/com.termux/files/usr/bin/bash

# Helper: detect terminal width safely
get_cols() {
  local c
  c=$(tput cols 2>/dev/null)
  if [ -z "$c" ] || [ "$c" -lt 20 ]; then
    c="${COLUMNS:-48}"
  fi
  echo "$c"
}

# Helper: read password showing '*' per character (with Backspace support)
read_pass_star() {
  local prompt="$1"
  local var_name="$2"
  local pass=""
  local ch=""

  printf "%s" "$prompt"
  while IFS= read -rsn1 ch; do
    if [[ "$ch" == $'\0' || "$ch" == $'\n' || "$ch" == $'\r' ]]; then
      break
    elif [[ "$ch" == $'\177' || "$ch" == $'\b' ]]; then
      if [ -n "$pass" ]; then
        pass="${pass%?}"
        printf "\b \b"
      fi
    else
      pass+="$ch"
      printf "*"
    fi
  done
  printf "\n"
  printf -v "$var_name" "%s" "$pass"
}

clear

cols=$(get_cols)
seed=$(( (RANDOM % 250) + 1 ))
figlet -f standard -w "$cols" -c "MH BANNER" | lolcat -f -S "$seed" 2>/dev/null || figlet -f standard -w "$cols" -c "MH BANNER"
echo ""

# 1. Banner name
read -rp "Enter your banner name: " banner_name
[ -z "$banner_name" ] && banner_name="MH MOSHIUR"

# 2. PS1 username
read -rp "Enter your user name: " user_name
[ -z "$user_name" ] && user_name="MH MOSHIUR"

# 3. Login credentials
echo ""
echo "--- Setup Login Lock ---" | lolcat -f 2>/dev/null || echo "--- Setup Login Lock ---"
read -rp "Set login username: " login_user
[ -z "$login_user" ] && login_user="admin"

read_pass_star "Set login password: " login_pass
[ -z "$login_pass" ] && login_pass="1234"

if [ -f "$HOME/.bashrc" ]; then
  cp "$HOME/.bashrc" "$HOME/.bashrc.bak"
fi

pass_hash=$(printf "%s" "$login_pass" | sha256sum | awk '{print $1}')

# Create ~/.mh_login.sh
cat > "$HOME/.mh_login.sh" << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash

trap '' INT TSTP

REQ_USER="__LOGIN_USER__"
REQ_HASH="__PASS_HASH__"
LOGIN_SEED=$(( (RANDOM % 250) + 1 ))

mh_get_cols() {
  local c
  c=$(tput cols 2>/dev/null)
  if [ -z "$c" ] || [ "$c" -lt 20 ]; then
    c="${COLUMNS:-48}"
  fi
  echo "$c"
}

mh_read_pass_star() {
  local prompt="$1"
  local var_name="$2"
  local pass=""
  local ch=""

  printf "%s" "$prompt"
  while IFS= read -rsn1 ch; do
    if [[ "$ch" == $'\0' || "$ch" == $'\n' || "$ch" == $'\r' ]]; then
      break
    elif [[ "$ch" == $'\177' || "$ch" == $'\b' ]]; then
      if [ -n "$pass" ]; then
        pass="${pass%?}"
        printf "\b \b"
      fi
    else
      pass+="$ch"
      printf "*"
    fi
  done
  printf "\n"
  printf -v "$var_name" "%s" "$pass"
}

mh_speak_robotic() {
  local text="$1"
  if command -v espeak-ng >/dev/null 2>&1; then
    espeak-ng -v en-us -p 25 -s 125 "$text" >/dev/null 2>&1 &
  elif command -v espeak >/dev/null 2>&1; then
    espeak -v en-us -p 25 -s 125 "$text" >/dev/null 2>&1 &
  elif command -v termux-tts-speak >/dev/null 2>&1; then
    termux-tts-speak -p 0.55 -r 0.85 "$text" >/dev/null 2>&1 &
  fi
}

mh_lolcat() {
  lolcat -f -S "$LOGIN_SEED" 2>/dev/null || cat
}

mh_show_logo() {
  clear
  local cols
  cols=$(mh_get_cols)
  local gate_block=""

  local logo_lines=(
    "+=========================+"
    "|   [ MH // CYBERNET ]    |"
    "|     .---.  .---.        |"
    "|    /     \\/     \\       |"
    "|    |  [ROOT-GATE] |     |"
    "|    \\     /\\     /       |"
    "|     '---'  '---'        |"
    "|   LOCKDOWN PROTOCOL     |"
    "+=========================+"
  )

  for line in "${logo_lines[@]}"; do
    local pad=$(( (cols - ${#line}) / 2 ))
    (( pad < 0 )) && pad=0
    gate_block+=$(printf "%*s%s\n" "$pad" "" "$line")$'\n'
  done

  gate_block+=$'\n'

  local credit="CREATED BY MH MOSHIUR"
  local credit_inner=" ${credit} "
  local target_w=$(( cols > 40 ? cols - 4 : cols ))
  (( target_w > 50 )) && target_w=50
  local rem=$(( target_w - ${#credit_inner} ))
  (( rem < 4 )) && rem=4
  local left_eq=$(( rem / 2 ))
  local right_eq=$(( rem - left_eq ))
  local credit_line
  credit_line="$(printf '=%.0s' $(seq 1 "$left_eq"))${credit_inner}$(printf '=%.0s' $(seq 1 "$right_eq"))"

  local c_pad=$(( (cols - ${#credit_line}) / 2 ))
  (( c_pad < 0 )) && c_pad=0
  gate_block+=$(printf "%*s%s\n\n" "$c_pad" "" "$credit_line")$'\n'

  local msg="[ PLEASE LOGIN FIRST ]"
  local m_pad=$(( (cols - ${#msg}) / 2 ))
  (( m_pad < 0 )) && m_pad=0
  gate_block+=$(printf "%*s%s\n" "$m_pad" "" "$msg")$'\n'

  printf "%s" "$gate_block" | mh_lolcat
  echo ""
}

while true; do
  mh_show_logo
  printf "%s" "  Username: " | mh_lolcat
  read -r in_user
  echo ""
  mh_read_pass_star "  Password: " in_pass

  in_hash=$(printf "%s" "$in_pass" | sha256sum | awk '{print $1}')

  if [ "$in_user" = "$REQ_USER" ] && [ "$in_hash" = "$REQ_HASH" ]; then
    echo ""
    printf "%s\n" "  ACCESS GRANTED" | mh_lolcat
    mh_speak_robotic "Access granted"
    sleep 1.2
    break
  else
    echo ""
    printf "%s\n" "  ACCESS DENIED! Wrong username or password." | mh_lolcat
    sleep 1.2
  fi
done

trap - INT TSTP
EOF

chmod +x "$HOME/.mh_login.sh"

safe_login_user=$(printf '%s\n' "$login_user" | sed 's/[&/\]/\\&/g')
sed -i "s|__LOGIN_USER__|${safe_login_user}|g" "$HOME/.mh_login.sh"
sed -i "s|__PASS_HASH__|${pass_hash}|g" "$HOME/.mh_login.sh"

# Create ~/.bashrc
cat > "$HOME/.bashrc" << 'EOF'
# Interactive login gate
if [[ $- == *i* ]] && [ -f "$HOME/.mh_login.sh" ]; then
  . "$HOME/.mh_login.sh"
fi

clear

cols=$(tput cols 2>/dev/null)
if [ -z "$cols" ] || [ "$cols" -lt 20 ]; then
  cols="${COLUMNS:-48}"
fi

banner=$(figlet -f standard -w "$cols" -c "__BANNER_NAME__")
lines=()
while IFS= read -r line; do
  lines+=("$line")
done <<< "$banner"

credit_text="CREATED BY MH MOSHIUR"
credit_inner=" ${credit_text} "
target_w=$(( cols > 40 ? cols - 2 : cols ))
remaining=$(( target_w - ${#credit_inner} ))
(( remaining < 4 )) && remaining=4
left_eq=$(( remaining / 2 ))
right_eq=$(( remaining - left_eq ))

credit_line="$(printf '=%.0s' $(seq 1 "$left_eq"))${credit_inner}$(printf '=%.0s' $(seq 1 "$right_eq"))"
c_pad=$(( (cols - ${#credit_line}) / 2 ))
(( c_pad < 0 )) && c_pad=0
lines+=("$(printf "%*s%s" "$c_pad" "" "$credit_line")")

seed=$(( (RANDOM % 250) + 1 ))
total=${#lines[@]}
output=""

for ((i=0; i<total; i++)); do
  output+="${lines[$i]}"$'\n'
  colored=$(printf "%s" "$output" | lolcat -f -S "$seed" 2>/dev/null || printf "%s" "$output")
  printf "\033[H\033[J%s\n" "$colored"
  sleep 0.03
done

# Guarantee clean gap before PS1
echo ""

PS1='\[\e[1;38;5;196m\]┌\[\e[1;38;5;202m\]─\[\e[1;38;5;208m\]─\[\e[1;38;5;214m\][\[\e[1;38;5;220m\]__USER_NAME__\[\e[1;38;5;118m\]]\[\e[1;38;5;82m\]-\[\e[1;38;5;48m\][\[\e[1;38;5;51m\]\W\[\e[1;38;5;45m\]]\n\[\e[1;38;5;39m\]└\[\e[1;38;5;33m\]─\[\e[1;38;5;27m\]─\[\e[1;38;5;63m\]>\[\e[1;38;5;99m\]>\[\e[1;38;5;129m\]> \[\e[0m\]'
EOF

safe_banner=$(printf '%s\n' "$banner_name" | sed 's/[&/\]/\\&/g')
safe_user=$(printf '%s\n' "$user_name" | sed 's/[&/\]/\\&/g')

sed -i "s|__BANNER_NAME__|${safe_banner}|g" "$HOME/.bashrc"
sed -i "s|__USER_NAME__|${safe_user}|g" "$HOME/.bashrc"

echo ""
echo "Setup complete!" | lolcat -f 2>/dev/null || echo "Setup complete!"
echo "Type 'exit' and reopen Termux to test Auto-Fit Banner + Voice Login."
