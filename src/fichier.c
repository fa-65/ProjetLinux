#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "fichier.h"

/* Copie sûre avec terminaison garantie */
static void copierChamp(char *dest, const char *src, size_t taille) {
    strncpy(dest, src, taille - 1);
    dest[taille - 1] = '\0';
}

int chargerInventaire(Inventaire *inv) {
    initInventaire(inv);

    FILE *f = fopen(CHEMIN_DATA, "r");
    if (f == NULL) {
        /* Aucun fichier existant : inventaire vide, ce n'est pas bloquant */
        return 0;
    }

    char ligne[400];
    while (fgets(ligne, sizeof(ligne), f) != NULL && inv->nombre < MAX_EQUIP) {
        ligne[strcspn(ligne, "\n")] = '\0';
        if (strlen(ligne) == 0) continue;

        Equipement e;
        memset(&e, 0, sizeof(Equipement));

        char *token = strtok(ligne, ";");
        if (token == NULL) continue;
        e.id = atoi(token);

        token = strtok(NULL, ";"); if (token) copierChamp(e.nom, token, TAILLE_NOM);
        token = strtok(NULL, ";"); if (token) copierChamp(e.ip, token, TAILLE_IP);
        token = strtok(NULL, ";"); if (token) copierChamp(e.mac, token, TAILLE_MAC);
        token = strtok(NULL, ";"); if (token) copierChamp(e.localisation, token, TAILLE_LOC);
        token = strtok(NULL, ";"); if (token) copierChamp(e.date_ajout, token, TAILLE_DATE);

        inv->liste[inv->nombre] = e;
        inv->nombre++;
    }

    fclose(f);
    return inv->nombre;
}

int sauvegarderInventaire(const Inventaire *inv) {
    FILE *f = fopen(CHEMIN_DATA, "w");
    if (f == NULL) {
        perror("Erreur lors de l'ouverture du fichier de sauvegarde");
        return -1;
    }

    for (int i = 0; i < inv->nombre; i++) {
        const Equipement *e = &inv->liste[i];
        fprintf(f, "%d;%s;%s;%s;%s;%s\n",
                e->id, e->nom, e->ip, e->mac, e->localisation, e->date_ajout);
    }

    fclose(f);
    return inv->nombre;
}
