#!/bin/bash
###############################################################################
# sauvegarde.sh - Sauvegarde et restauration automatisées
#
# Peut être :
#   - "sourcé" par menu.sh (fournit les fonctions sauvegarder() et restaurer())
#   - exécuté directement en ligne de commande :
#       ./sauvegarde.sh sauvegarder /chemin/vers/dossier
#       ./sauvegarde.sh restaurer   backup/dossier_20260714_101500.tar.gz /chemin/destination
#   - appelé par cron (sauvegarde quotidienne) ou at (restauration ponctuelle)
###############################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$SCRIPT_DIR/backup"
mkdir -p "$BACKUP_DIR"

# Sauvegarder un répertoire : compression + horodatage automatique
sauvegarder() {
    local source="$1"

    if [[ -z "$source" ]]; then
        echo "Usage: sauvegarder <repertoire_a_sauvegarder>"
        return 1
    fi
    if [[ ! -d "$source" ]]; then
        echo "Erreur : '$source' n'est pas un répertoire valide."
        return 1
    fi

    local date_du_jour
    date_du_jour="$(date +%Y%m%d_%H%M%S)"
    local nom_dossier
    nom_dossier="$(basename "$source")"
    local archive="$BACKUP_DIR/${nom_dossier}_${date_du_jour}.tar.gz"

    tar -czf "$archive" -C "$(dirname "$source")" "$nom_dossier"

    if [[ $? -eq 0 ]]; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Sauvegarde réussie : $archive"
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Échec de la sauvegarde de '$source'"
        return 1
    fi
}

# Restaurer une sauvegarde vers un répertoire de destination
restaurer() {
    local archive="$1"
    local destination="$2"

    if [[ -z "$archive" || -z "$destination" ]]; then
        echo "Usage: restaurer <archive.tar.gz> <destination>"
        return 1
    fi
    if [[ ! -f "$archive" ]]; then
        echo "Erreur : l'archive '$archive' est introuvable."
        return 1
    fi

    mkdir -p "$destination"
    tar -xzf "$archive" -C "$destination"

    if [[ $? -eq 0 ]]; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Restauration réussie dans '$destination'"
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Échec de la restauration."
        return 1
    fi
}

# --- Permet l'exécution directe en ligne de commande (cron / at / manuel) ---
# Ne s'exécute que si le script est appelé directement, pas s'il est "sourcé".
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    case "$1" in
        sauvegarder)
            sauvegarder "$2"
            ;;
        restaurer)
            restaurer "$2" "$3"
            ;;
        *)
            echo "Usage :"
            echo "  $0 sauvegarder <repertoire>"
            echo "  $0 restaurer <archive.tar.gz> <destination>"
            exit 1
            ;;
    esac
fi
