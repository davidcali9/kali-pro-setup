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

# -----------------------------------------
# Extracción de puertos en nmap grepeable
# -----------------------------------------
function extractPorts(){
        ports="$(cat $1 | grep -oP '\d{1,5}/open' | awk '{print $1}' FS='/' | xargs | tr ' ' ',')"
        ip_address="$(cat $1 | grep -oP '\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}' | sort -u | head -n 1)"
        echo -e "\n[*] Información extraida...\n" > extractPorts.tmp
        echo -e "\t[*] Dirección IP: $ip_address"  >> extractPorts.tmp
        echo -e "\t[*] Puertos abiertos: $ports\n"  >> extractPorts.tmp
        echo $ports | tr -d '\n' | xclip -sel clip
        echo -e "[*] Puertos copiados al portapapeles\n"  >> extractPorts.tmp
        cat extractPorts.tmp; rm extractPorts.tmp
}

#------------------------------------
# Creación de carpetas para maquina
#------------------------------------

function testGo(){
	if [[ -z "${1:-}" ]]; then
		echo "Uso: $0 <nombre_maquina>"
		return 1 2>/dev/null || exit 1
	fi

	MAQUINA="$1"

	if mkdir -p "$MAQUINA"/{enum/nmap,burst,tmp,post} && cd "$MAQUINA/enum/nmap"; then
		echo "Listo, dale con la silla"
	else
		echo "Error: tu nivel en la piramide es muy bajo para crear directorios."
		return 1 2>/dev/null || exit 1
	fi
}

# --------------------------------------------
# Configuración de TARGET global persistente
# --------------------------------------------

# Ruta del archivo que guarda el target actual
TARGET_FILE="${HOME}/.config/target"

# Si el archivo existe y no está vacío, carga la variable
if [[ -s "$TARGET_FILE" ]]; then
  export TARGET="$(<"$TARGET_FILE")"
fi

# Establece un nuevo TARGET y lo guarda
settarget() {
  if [[ -z "$1" ]]; then
    echo "Uso: settarget <valor>"
    return 1
  fi

  mkdir -p "$(dirname "$TARGET_FILE")"
  echo "$1" > "$TARGET_FILE"
  export TARGET="$1"
  echo "TARGET establecido: $TARGET"
}

# Borra el TARGET actual
cleartarget() {
  : > "$TARGET_FILE"
  unset TARGET
  echo "TARGET enviado con San Pedro"
}

# Muestra el valor actual
showtarget() {
  if [[ -z "${TARGET:-}" ]]; then
    echo "TARGET no establecido"
  else
    echo "TARGET = $TARGET"
  fi
}

# Alias cómodo
alias tshow='showtarget'
EOF

echo "[+] Instalando tema Dracula para qterminal..."
git clone https://github.com/dracula/qterminal.git ~/dracula-qterminal

mkdir -p ~/.config/qterminal.org/color-schemes
cp ~/dracula-qterminal/*.colorscheme ~/.config/qterminal.org/color-schemes/

echo "[+] Limpieza..."
rm -rf ~/dracula-qterminal

echo "[✔] Instalación completada."
echo "👉 Cierra sesión o reinicia para aplicar ZSH."
