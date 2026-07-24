#!/bin/bash
# install.sh - prépare l'environnement du projet
# Usage : ./install.sh

set -e

echo "=== Installation du ProjetLinux ==="

# 1. Rendre les scripts exécutables
chmod +x menu.sh sauvegarde.sh install.sh 2>/dev/null

# 2. Vérifier la présence des outils nécessaires
for cmd in gcc make gdb; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "[!] '$cmd' n'est pas installé."
        echo "    Sur Debian/Ubuntu : sudo apt install build-essential gdb"
    else
        echo "[OK] $cmd trouvé."
    fi
done

# 3. Créer les dossiers nécessaires s'ils n'existent pas
mkdir -p data backup docs bin

# 4. Créer le fichier de données s'il n'existe pas
touch data/equipements.txt

# 5. Compiler le programme C
echo "=== Compilation du programme C (make) ==="
make

echo "=== Installation terminée ==="
echo "Lancez le menu avec : ./menu.sh"
