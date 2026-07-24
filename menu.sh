#!/bin/bash
###############################################################################
# menu.sh - Menu interactif d'administration Linux (Partie 1 du projet)
###############################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

source "$SCRIPT_DIR/sauvegarde.sh"   # fournit sauvegarder() et restaurer()

pause() {
    read -rp $'\nAppuyez sur [Entrée] pour continuer...' _
}

# Lecture robuste d'une saisie : supprime un éventuel \r (terminaux Windows/WSL)
# et les espaces de début/fin, pour que les comparaisons ("o" == "o") soient fiables.
lire() {
    local prompt="$1" __var="$2" valeur
    if ! read -rp "$prompt" valeur; then
        echo -e "\n[Entrée terminée (EOF). Fermeture du programme.]"
        exit 0
    fi
    valeur="${valeur%$'\r'}"
    valeur="${valeur#"${valeur%%[![:space:]]*}"}"
    valeur="${valeur%"${valeur##*[![:space:]]}"}"
    printf -v "$__var" '%s' "$valeur"
}

# Confirmation o/n tolérante (o, O, oui, y, yes)
confirmer() {
    case "${1,,}" in
        o|oui|y|yes) return 0 ;;
        *) return 1 ;;
    esac
}

# Vrai si $1 est un entier positif (utile pour valider un PID)
est_numerique() {
    [[ "$1" =~ ^[0-9]+$ ]]
}

###############################################################################
# 1. GESTION DES REPERTOIRES
###############################################################################
menu_repertoires() {
    local choix d nd c
    while true; do
        echo -e "\n----- GESTION DES REPERTOIRES -----"
        echo "1) Créer un dossier"
        echo "2) Supprimer un dossier"
        echo "3) Renommer un dossier"
        echo "4) Afficher le contenu d'un dossier"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1)
                lire "Chemin du dossier à créer : " d
                if mkdir -p -- "$d"; then
                    echo "Dossier '$d' créé."
                else
                    echo "Échec de la création de '$d'."
                fi
                ;;
            2)
                lire "Chemin du dossier à supprimer : " d
                if [[ ! -e "$d" ]]; then
                    echo "Erreur : '$d' n'existe pas (répertoire courant : $(pwd))."
                else
                    lire "Confirmer la suppression de '$d' ? (o/n) : " c
                    if confirmer "$c"; then
                        rm -rf -- "$d" && echo "Dossier supprimé." || echo "Échec de la suppression."
                    else
                        echo "Annulé."
                    fi
                fi
                ;;
            3)
                lire "Dossier actuel (chemin exact) : " d
                if [[ ! -d "$d" ]]; then
                    echo "Erreur : '$d' n'est pas un dossier valide (répertoire courant : $(pwd))."
                    echo "Astuce : utilisez le chemin absolu, ou celui affiché par l'option 4."
                else
                    lire "Nouveau nom (ou chemin complet) : " nd
                    mv -- "$d" "$nd" && echo "Dossier renommé en '$nd'." || echo "Échec du renommage."
                fi
                ;;
            4)
                lire "Chemin du dossier à afficher : " d
                if [[ -d "$d" ]]; then
                    ls -la -- "$d"
                else
                    echo "Erreur : '$d' n'est pas un dossier valide."
                fi
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 2. GESTION DES FICHIERS
###############################################################################
menu_fichiers() {
    local choix f src dst rep c
    while true; do
        echo -e "\n----- GESTION DES FICHIERS -----"
        echo "1) Créer un fichier"
        echo "2) Copier un fichier"
        echo "3) Déplacer un fichier"
        echo "4) Supprimer un fichier"
        echo "5) Rechercher un fichier"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1)
                lire "Nom du fichier à créer : " f
                touch -- "$f" && echo "Fichier '$f' créé." || echo "Échec de la création."
                ;;
            2)
                lire "Fichier source : " src
                if [[ ! -f "$src" ]]; then
                    echo "Erreur : '$src' n'existe pas."
                else
                    lire "Destination : " dst
                    cp -- "$src" "$dst" && echo "Copié vers '$dst'." || echo "Échec de la copie."
                fi
                ;;
            3)
                lire "Fichier source : " src
                if [[ ! -f "$src" ]]; then
                    echo "Erreur : '$src' n'existe pas."
                else
                    lire "Destination : " dst
                    mv -- "$src" "$dst" && echo "Déplacé vers '$dst'." || echo "Échec du déplacement."
                fi
                ;;
            4)
                lire "Fichier à supprimer : " f
                if [[ ! -e "$f" ]]; then
                    echo "Erreur : '$f' n'existe pas (répertoire courant : $(pwd))."
                else
                    lire "Confirmer la suppression de '$f' ? (o/n) : " c
                    if confirmer "$c"; then
                        rm -f -- "$f" && echo "Fichier supprimé." || echo "Échec de la suppression."
                    else
                        echo "Annulé."
                    fi
                fi
                ;;
            5)
                lire "Nom (ou motif) du fichier à rechercher : " f
                lire "Dossier de départ (Entrée = .) : " rep
                rep="${rep:-.}"
                find "$rep" -iname "*$f*" 2>/dev/null
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 3. GESTION DES PERMISSIONS
###############################################################################
menu_permissions() {
    local choix f mode prop expr
    while true; do
        echo -e "\n----- GESTION DES PERMISSIONS -----"
        echo "1) Changer les permissions (chmod, mode numérique ex: 755)"
        echo "2) Changer le propriétaire (chown)"
        echo "3) Afficher les permissions d'un fichier/dossier"
        echo "4) Modification avancée (symbolique, ex: u+x,g-w,o=r)"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1)
                lire "Fichier/dossier : " f
                if [[ ! -e "$f" ]]; then
                    echo "Erreur : '$f' n'existe pas."
                else
                    lire "Mode (ex: 755) : " mode
                    chmod "$mode" -- "$f" && echo "Permissions modifiées." || echo "Échec (mode invalide ?)."
                fi
                ;;
            2)
                lire "Fichier/dossier : " f
                if [[ ! -e "$f" ]]; then
                    echo "Erreur : '$f' n'existe pas."
                else
                    lire "Nouveau propriétaire (user:group) : " prop
                    sudo chown "$prop" -- "$f" && echo "Propriétaire modifié." \
                        || echo "Échec (droits root requis, essayez avec sudo)."
                fi
                ;;
            3)
                lire "Fichier/dossier : " f
                if [[ -e "$f" ]]; then
                    ls -ld -- "$f"
                    stat -- "$f" 2>/dev/null
                else
                    echo "Erreur : '$f' n'existe pas."
                fi
                ;;
            4)
                lire "Fichier/dossier : " f
                if [[ ! -e "$f" ]]; then
                    echo "Erreur : '$f' n'existe pas."
                else
                    lire "Expression symbolique (ex: u+x,g-w,o=r) : " expr
                    chmod "$expr" -- "$f" && echo "Permissions modifiées." || echo "Échec (expression invalide ?)."
                fi
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 4. RECHERCHE
###############################################################################
menu_recherche() {
    local choix f rep texte cible u p
    while true; do
        echo -e "\n----- RECHERCHE -----"
        echo "1) Rechercher un fichier"
        echo "2) Rechercher un texte dans un fichier"
        echo "3) Rechercher un utilisateur"
        echo "4) Rechercher un processus"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1)
                lire "Nom (ou motif) du fichier : " f
                lire "Dossier de départ (Entrée = .) : " rep
                rep="${rep:-.}"
                find "$rep" -iname "*$f*" 2>/dev/null
                ;;
            2)
                lire "Texte à rechercher : " texte
                lire "Dans quel fichier/dossier ? : " cible
                if [[ ! -e "$cible" ]]; then
                    echo "Erreur : '$cible' n'existe pas."
                else
                    grep -rn --color=auto -- "$texte" "$cible" 2>/dev/null \
                        || echo "Aucune occurrence de \"$texte\" trouvée."
                fi
                ;;
            3)
                lire "Nom d'utilisateur à rechercher : " u
                getent passwd "$u" && id "$u" || echo "Utilisateur introuvable."
                ;;
            4)
                lire "Nom (ou motif) du processus : " p
                ps aux | grep -i -- "$p" | grep -v grep || echo "Aucun processus trouvé."
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 5. SURVEILLANCE DU SYSTEME
###############################################################################
menu_surveillance() {
    local choix
    while true; do
        echo -e "\n----- SURVEILLANCE DU SYSTEME -----"
        echo "1) Mémoire utilisée"
        echo "2) Espace disque"
        echo "3) Utilisateurs connectés"
        echo "4) Charge processeur"
        echo "5) Tout afficher"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1) free -h ;;
            2) df -h ;;
            3) who ; echo "---" ; w ;;
            4) uptime ; echo "---" ; top -bn1 | head -n 12 ;;
            5)
                echo "== Mémoire ==";     free -h
                echo "== Disque ==";      df -h
                echo "== Utilisateurs ==";who
                echo "== Charge CPU ==";  uptime
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 6. GESTION DES PROCESSUS
###############################################################################
menu_processus() {
    local choix p pid sig c
    while true; do
        echo -e "\n----- GESTION DES PROCESSUS -----"
        echo "1) Afficher les processus"
        echo "2) Rechercher un processus"
        echo "3) Arrêter un processus (kill -9)"
        echo "4) Envoyer un signal personnalisé"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1) ps aux ;;
            2)
                lire "Nom (ou motif) du processus : " p
                ps aux | grep -i -- "$p" | grep -v grep || echo "Aucun processus trouvé."
                ;;
            3)
                lire "PID du processus à arrêter : " pid
                if ! est_numerique "$pid"; then
                    echo "Erreur : le PID doit être un nombre (utilisez l'option 2 pour le trouver)."
                elif ! kill -0 "$pid" 2>/dev/null; then
                    echo "Erreur : aucun processus actif avec le PID $pid."
                else
                    lire "Confirmer kill -9 sur le PID $pid ? (o/n) : " c
                    if confirmer "$c"; then
                        kill -9 "$pid" && echo "Processus $pid arrêté." || echo "Échec de l'arrêt."
                    else
                        echo "Annulé."
                    fi
                fi
                ;;
            4)
                lire "PID du processus : " pid
                if ! est_numerique "$pid"; then
                    echo "Erreur : le PID doit être un nombre (utilisez l'option 2 pour le trouver)."
                else
                    lire "Signal à envoyer (ex: SIGTERM, SIGSTOP, SIGCONT, 15, 19...) : " sig
                    kill -s "$sig" "$pid" && echo "Signal $sig envoyé au PID $pid." || echo "Échec de l'envoi du signal."
                fi
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 7. SAUVEGARDE AUTOMATIQUE (délègue à sauvegarde.sh)
###############################################################################
menu_sauvegarde_auto() {
    local choix rep arch dest
    while true; do
        echo -e "\n----- SAUVEGARDE AUTOMATIQUE -----"
        echo "1) Sauvegarder un répertoire (compression + horodatage automatique)"
        echo "2) Restaurer une sauvegarde"
        echo "3) Lister les sauvegardes disponibles"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1)
                lire "Répertoire à sauvegarder : " rep
                sauvegarder "$rep"
                ;;
            2)
                echo "Sauvegardes disponibles :"
                ls -1 "$SCRIPT_DIR/backup" 2>/dev/null
                lire "Nom de l'archive à restaurer (dans backup/) : " arch
                if [[ ! -f "$SCRIPT_DIR/backup/$arch" ]]; then
                    echo "Erreur : l'archive '$arch' est introuvable dans backup/."
                else
                    lire "Dossier de destination pour la restauration : " dest
                    restaurer "$SCRIPT_DIR/backup/$arch" "$dest"
                fi
                ;;
            3)
                ls -lh "$SCRIPT_DIR/backup" 2>/dev/null
                ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 8. PLANIFICATION (cron / at)
###############################################################################
menu_planification() {
    local choix rep heure h m ligne arch dest quand
    while true; do
        echo -e "\n----- PLANIFICATION -----"
        echo "1) Programmer une sauvegarde quotidienne (cron)"
        echo "2) Programmer une restauration ponctuelle (at)"
        echo "3) Voir les tâches cron actuelles"
        echo "4) Voir les tâches at actuelles"
        echo "0) Retour au menu principal"
        lire "Choix : " choix
        case "$choix" in
            1)
                lire "Répertoire à sauvegarder chaque jour : " rep
                if [[ ! -d "$rep" ]]; then
                    echo "Erreur : '$rep' n'est pas un répertoire valide."
                else
                    lire "Heure d'exécution (HH:MM, 24h, ex: 23:30) : " heure
                    if [[ ! "$heure" =~ ^([01][0-9]|2[0-3]):[0-5][0-9]$ ]]; then
                        echo "Erreur : format invalide. Utilisez HH:MM, par exemple 23:30."
                    else
                        h="${heure%%:*}"
                        m="${heure##*:}"
                        ligne="$m $h * * * $SCRIPT_DIR/sauvegarde.sh sauvegarder \"$rep\" >> $SCRIPT_DIR/backup/cron.log 2>&1"
                        if ( crontab -l 2>/dev/null; echo "$ligne" ) | crontab -; then
                            echo "Tâche cron installée avec succès :"
                            echo "  $ligne"
                        else
                            echo "Échec de l'installation de la tâche cron (vérifiez 'crontab -l')."
                        fi
                    fi
                fi
                ;;
            2)
                if ! command -v at >/dev/null 2>&1; then
                    echo "'at' n'est pas installé (sudo apt install at)."
                else
                    echo "Sauvegardes disponibles :"
                    ls -1 "$SCRIPT_DIR/backup" 2>/dev/null
                    lire "Archive à restaurer (dans backup/) : " arch
                    if [[ ! -f "$SCRIPT_DIR/backup/$arch" ]]; then
                        echo "Erreur : l'archive '$arch' est introuvable dans backup/."
                    else
                        lire "Dossier de destination : " dest
                        lire "Quand ? (ex: 'now + 2 minutes', '18:00') : " quand
                        if echo "$SCRIPT_DIR/sauvegarde.sh restaurer \"$SCRIPT_DIR/backup/$arch\" \"$dest\"" | at "$quand" 2>/tmp/at_err.$$; then
                            echo "Restauration planifiée."
                        else
                            echo "Échec de la planification :"
                            cat /tmp/at_err.$$ 2>/dev/null
                        fi
                        rm -f /tmp/at_err.$$
                    fi
                fi
                ;;
            3) crontab -l 2>/dev/null || echo "Aucune tâche cron pour cet utilisateur." ;;
            4) atq 2>/dev/null || echo "Aucune tâche 'at' en attente." ;;
            0) return ;;
            *) echo "Choix invalide." ;;
        esac
        pause
    done
}

###############################################################################
# 9. PROGRAMME C (inventaire)
###############################################################################
lancer_inventaire() {
    if [[ ! -x "$SCRIPT_DIR/bin/inventaire" ]]; then
        echo "Le programme n'est pas compilé. Compilation avec make..."
        (cd "$SCRIPT_DIR" && make)
    fi
    "$SCRIPT_DIR/bin/inventaire"
    pause
}

###############################################################################
# MENU PRINCIPAL
###############################################################################
menu_principal() {
    local choix
    while true; do
        echo -e "\n=================================================="
        echo "   SYSTEME D'ADMINISTRATION LINUX AUTOMATISE"
        echo "=================================================="
        echo "1) Gestion des répertoires"
        echo "2) Gestion des fichiers"
        echo "3) Gestion des permissions"
        echo "4) Recherche"
        echo "5) Surveillance du système"
        echo "6) Gestion des processus"
        echo "7) Sauvegarde automatique"
        echo "8) Planification (cron / at)"
        echo "9) Programme d'inventaire (C)"
        echo "0) Quitter"
        lire "Votre choix : " choix
        case "$choix" in
            1) menu_repertoires ;;
            2) menu_fichiers ;;
            3) menu_permissions ;;
            4) menu_recherche ;;
            5) menu_surveillance ;;
            6) menu_processus ;;
            7) menu_sauvegarde_auto ;;
            8) menu_planification ;;
            9) lancer_inventaire ;;
            0) echo "Au revoir." ; exit 0 ;;
            *) echo "Choix invalide." ;;
        esac
    done
}

menu_principal
