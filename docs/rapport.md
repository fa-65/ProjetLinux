# Rapport de projet
## Système d'administration Linux automatisé

---

## Page de garde
- Nom de l'établissement / du module
- Titre du projet : *Conception et développement d'un système d'administration Linux automatisé*
- Nom(s) de l'étudiant(e)/des étudiant(e)s
- Encadrant(e)
- Année universitaire

---

## Résumé
*(5 à 10 lignes résumant l'objectif, la méthode et les résultats du projet : un menu Bash
d'administration système couplé à un programme C de gestion d'inventaire, avec compilation
via Makefile, débogage gdb, et gestion de versions Git.)*

---

## Introduction
- Contexte : les tâches quotidiennes d'un administrateur système
- Problématique : automatiser ces tâches de façon fiable et reproductible
- Objectifs du projet
- Plan du rapport

---

## Présentation de Linux
- Historique bref, philosophie (logiciel libre, modularité)
- Le shell Bash : rôle, interprétation de commandes
- Notions essentielles utilisées : fichiers, permissions, processus, cron/at

---

## Analyse des besoins
- Besoins fonctionnels (liste des 8 modules du cahier des charges)
- Besoins non fonctionnels (portabilité, robustesse, simplicité d'utilisation)
- Utilisateurs cibles : administrateurs système

---

## Conception
- Architecture générale (schéma : menu.sh <-> sauvegarde.sh <-> programme C)
- Choix techniques : Bash pour l'administration, C pour la gestion de données structurées
- Structure des fichiers du projet (arborescence, cf. README.md)
- Format du fichier de données `equipements.txt` (champs séparés par `;`)
- Diagramme de la structure `Equipement` (C)

---

## Description des scripts Bash
Pour chaque script (`menu.sh`, `sauvegarde.sh`, `install.sh`) :
- Rôle
- Fonctions principales
- Extraits de code commentés
- Exemple d'exécution

Détailler en particulier :
1. Gestion des répertoires / fichiers / permissions
2. Recherche (fichier, texte, utilisateur, processus)
3. Surveillance système (mémoire, disque, utilisateurs, charge CPU)
4. Gestion des processus (affichage, recherche, arrêt, signaux)
5. Sauvegarde automatique (compression, horodatage, restauration)
6. Planification avec `cron` et `at`

---

## Description du programme C
- Structures de données (`Equipement`, `Inventaire`)
- Organisation des fichiers (`main.c`, `equipement.c/h`, `fichier.c/h`)
- Algorithmes clés : ajout (génération d'ID), suppression (décalage du tableau),
  recherche (`strstr`), chargement/sauvegarde (format texte `;`)
- Compilation (Makefile) et débogage (gdb)

---

## Difficultés rencontrées
*(À compléter avec votre propre expérience, par ex. : gestion du tampon `stdin` en C,
synchronisation entre les deux parties, permissions nécessitant `sudo`, etc.)*

---

## Captures d'écran
*(Insérer ici des captures : menu principal, chaque sous-menu, exécution du programme C,
résultat d'une sauvegarde/restauration, tâche cron installée (`crontab -l`), session gdb.)*

---

## Conclusion
- Bilan par rapport aux objectifs
- Limites actuelles
- Perspectives d'amélioration (interface graphique, base de données, journalisation avancée...)

---

## Bibliographie
- Documentation `man bash`, `man cron`, `man at`, `man gcc`, `man gdb`
- *(Ajouter vos sources : cours, sites, ouvrages consultés)*
