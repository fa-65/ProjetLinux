# ProjetLinux — Système d'administration Linux automatisé

Projet académique combinant :
- **Partie 1 (Bash)** : un menu interactif d'administration système (répertoires, fichiers,
  permissions, recherche, surveillance, processus, sauvegarde, planification).
- **Partie 2 (C)** : un programme de gestion d'inventaire informatique (CRUD sur des équipements),
  compilé avec `gcc`/`make` et débogable avec `gdb`.

## Arborescence

```
ProjetLinux/
├── README.md
├── Makefile
├── menu.sh          # Menu principal Bash (Partie 1)
├── sauvegarde.sh     # Script de sauvegarde/restauration (utilisé par menu.sh, cron, at)
├── install.sh        # Installation / préparation de l'environnement
├── src/
│   ├── main.c
│   ├── fichier.c
│   ├── fichier.h
│   ├── equipement.c
│   └── equipement.h
├── data/
│   └── equipements.txt   # Fichier de données de l'inventaire (Partie 2)
├── backup/                # Sauvegardes générées par sauvegarde.sh
└── docs/
    └── rapport.md         # Squelette du rapport (à compléter, puis exporter en PDF)
```

## Installation rapide

```bash
git clone <votre-depot>
cd ProjetLinux
chmod +x install.sh
./install.sh
```

`install.sh` rend les scripts exécutables et compile le programme C via `make`.

## Utilisation

```bash
./menu.sh            # Lance le menu Bash (Partie 1)
./bin/inventaire      # Lance le programme C (Partie 2) — accessible aussi depuis menu.sh
```

## Compilation manuelle (Partie 2)

```bash
make          # compile -> bin/inventaire
make clean    # nettoie les fichiers objets et le binaire
```

## Débogage

```bash
make debug          # compile avec -g (symboles de debug)
gdb ./bin/inventaire
```

## Planification (Partie 1, point 8)

Voir la section « Planification » du menu (option 8), qui installe automatiquement :
- une tâche **cron** quotidienne de sauvegarde,
- une tâche **at** ponctuelle de restauration.

## Rapport

Le fichier `docs/rapport.md` contient le squelette complet (toutes les sections demandées).
Il est à compléter avec vos captures d'écran, puis à exporter en PDF (`docs/rapport.pdf`).
