#!/bin/bash

echo "[+] Actualizando Kali..."
sudo apt update && sudo apt full-upgrade -y

echo "[+] Instalando ZSH..."
sudo apt install -y zsh git curl

echo "[+] Cambiando shell por defecto a ZSH..."
chsh -s $(which zsh)

echo "[+] Instalando Oh My Zsh..."
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

echo "[+] Instalando Powerlevel10k..."
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
~/.oh-my-zsh/custom/themes/powerlevel10k

echo "[+] Configurando Powerlevel10k..."
sed -i 's/ZSH_THEME=".*"/ZSH_THEME="powerlevel10k\/powerlevel10k"/' ~/.zshrc

echo "[+] Instalando plugins ZSH..."
git clone https://github.com/zsh-users/zsh-autosuggestions \
~/.oh-my-zsh/custom/plugins/zsh-autosuggestions

git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting

sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' ~/.zshrc

echo "[+] Añadiendo alias de hacking..."
cat << 'EOF' >> ~/.zshrc

# --- Alias Red Team ---
alias ll='ls -la'
alias la='ls -A'
alias l='ls -CF'

# nmap básicos
alias scan='nmap -sC -sV'
alias fastscan='nmap -T4 -F'

# Gobuster / FFUF
alias gob='gobuster dir -u'
alias ff='ffuf -u'

# servidor HTTP rápido
alias pyserver='python3 -m http.server 80'

# navegación rápida
alias tools='cd ~/tools'
alias labs='cd ~/labs'
alias repos='cd ~/repos'
alias notes='cd ~/notes'
EOF

echo "[+] Instalando tema Dracula para qterminal..."
git clone https://github.com/dracula/qterminal.git ~/dracula-qterminal

mkdir -p ~/.config/qterminal.org/color-schemes
cp ~/dracula-qterminal/*.colorscheme ~/.config/qterminal.org/color-schemes/

echo "[+] Limpieza..."
rm -rf ~/dracula-qterminal

echo "[✔] Instalación completada."
echo "👉 Cierra sesión o reinicia para aplicar ZSH."
