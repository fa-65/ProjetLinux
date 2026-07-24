#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "equipement.h"
#include "fichier.h"

static void lireLigne(char *buffer, int taille) {
    if (fgets(buffer, taille, stdin) != NULL) {
        size_t len = strlen(buffer);
        if (len > 0 && buffer[len - 1] == '\n') {
            buffer[len - 1] = '\0';
        } else {
            int c;
            while ((c = getchar()) != '\n' && c != EOF) ;
        }
    }
}

static void afficherMenu(void) {
    printf("\n===== GESTION D'INVENTAIRE INFORMATIQUE =====\n");
    printf("1. Ajouter un équipement\n");
    printf("2. Modifier un équipement\n");
    printf("3. Supprimer un équipement\n");
    printf("4. Rechercher un équipement\n");
    printf("5. Afficher tous les équipements\n");
    printf("6. Sauvegarder dans le fichier\n");
    printf("0. Quitter\n");
    printf("Choix : ");
}

int main(void) {
    Inventaire inv;
    int nb = chargerInventaire(&inv);
    printf("%d équipement(s) chargé(s) depuis %s\n", nb, CHEMIN_DATA);

    char choixStr[8];
    int choix;
    int modifieNonSauvegarde = 0;

    do {
        afficherMenu();
        lireLigne(choixStr, sizeof(choixStr));
        choix = atoi(choixStr);

        switch (choix) {
            case 1:
                if (ajouterEquipement(&inv)) modifieNonSauvegarde = 1;
                break;
            case 2:
                if (modifierEquipement(&inv)) modifieNonSauvegarde = 1;
                break;
            case 3:
                if (supprimerEquipement(&inv)) modifieNonSauvegarde = 1;
                break;
            case 4:
                rechercherEquipement(&inv);
                break;
            case 5:
                afficherTous(&inv);
                break;
            case 6:
                if (sauvegarderInventaire(&inv) >= 0) {
                    printf("Inventaire sauvegardé dans %s\n", CHEMIN_DATA);
                    modifieNonSauvegarde = 0;
                }
                break;
            case 0:
                if (modifieNonSauvegarde) {
                    sauvegarderInventaire(&inv);
                    printf("Modifications sauvegardées automatiquement avant de quitter.\n");
                }
                printf("Au revoir.\n");
                break;
            default:
                printf("Choix invalide, réessayez.\n");
        }
    } while (choix != 0);

    return 0;
}
