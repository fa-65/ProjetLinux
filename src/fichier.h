#ifndef FICHIER_H
#define FICHIER_H

#include "equipement.h"

#define CHEMIN_DATA "data/equipements.txt"

/* Charge l'inventaire depuis CHEMIN_DATA. Retourne le nombre d'équipements chargés. */
int chargerInventaire(Inventaire *inv);

/* Sauvegarde l'inventaire dans CHEMIN_DATA. Retourne le nombre d'équipements écrits, -1 en cas d'erreur. */
int sauvegarderInventaire(const Inventaire *inv);

#endif /* FICHIER_H */
