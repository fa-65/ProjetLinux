#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "equipement.h"

/* Lecture sécurisée d'une ligne au clavier (remplace scanf pour éviter les
   problèmes de tampon et permettre les espaces dans les chaînes). */
static void lireLigne(char *buffer, int taille) {
    if (fgets(buffer, taille, stdin) != NULL) {
        size_t len = strlen(buffer);
        if (len > 0 && buffer[len - 1] == '\n') {
            buffer[len - 1] = '\0';
        } else {
            int c;
            while ((c = getchar()) != '\n' && c != EOF) ; /* vide le reste du tampon */
        }
    }
}

void initInventaire(Inventaire *inv) {
    inv->nombre = 0;
}

int genererNouvelId(const Inventaire *inv) {
    int maxId = 0;
    for (int i = 0; i < inv->nombre; i++) {
        if (inv->liste[i].id > maxId) maxId = inv->liste[i].id;
    }
    return maxId + 1;
}

static int trouverIndexParId(const Inventaire *inv, int id) {
    for (int i = 0; i < inv->nombre; i++) {
        if (inv->liste[i].id == id) return i;
    }
    return -1;
}

int ajouterEquipement(Inventaire *inv) {
    if (inv->nombre >= MAX_EQUIP) {
        printf("Inventaire plein (%d équipements max).\n", MAX_EQUIP);
        return 0;
    }

    Equipement e;
    memset(&e, 0, sizeof(Equipement));
    e.id = genererNouvelId(inv);

    printf("\n--- Ajout d'un équipement (ID auto = %d) ---\n", e.id);
    printf("Nom          : "); lireLigne(e.nom, TAILLE_NOM);
    printf("Adresse IP   : "); lireLigne(e.ip, TAILLE_IP);
    printf("Adresse MAC  : "); lireLigne(e.mac, TAILLE_MAC);
    printf("Localisation : "); lireLigne(e.localisation, TAILLE_LOC);
    printf("Date d'ajout (AAAA-MM-JJ) : "); lireLigne(e.date_ajout, TAILLE_DATE);

    inv->liste[inv->nombre] = e;
    inv->nombre++;
    printf("Équipement ajouté avec succès (ID %d).\n", e.id);
    return 1;
}

int modifierEquipement(Inventaire *inv) {
    char buf[16];
    printf("ID de l'équipement à modifier : ");
    lireLigne(buf, sizeof(buf));
    int id = atoi(buf);

    int idx = trouverIndexParId(inv, id);
    if (idx == -1) {
        printf("Aucun équipement avec l'ID %d.\n", id);
        return 0;
    }

    Equipement *e = &inv->liste[idx];
    char tmp[TAILLE_LOC];
    printf("Laissez le champ vide pour conserver la valeur actuelle.\n");

    printf("Nom [%s] : ", e->nom);
    lireLigne(tmp, TAILLE_NOM);
    if (strlen(tmp) > 0) strncpy(e->nom, tmp, TAILLE_NOM - 1);

    printf("IP [%s] : ", e->ip);
    lireLigne(tmp, TAILLE_IP);
    if (strlen(tmp) > 0) strncpy(e->ip, tmp, TAILLE_IP - 1);

    printf("MAC [%s] : ", e->mac);
    lireLigne(tmp, TAILLE_MAC);
    if (strlen(tmp) > 0) strncpy(e->mac, tmp, TAILLE_MAC - 1);

    printf("Localisation [%s] : ", e->localisation);
    lireLigne(tmp, TAILLE_LOC);
    if (strlen(tmp) > 0) strncpy(e->localisation, tmp, TAILLE_LOC - 1);

    printf("Date d'ajout [%s] : ", e->date_ajout);
    lireLigne(tmp, TAILLE_DATE);
    if (strlen(tmp) > 0) strncpy(e->date_ajout, tmp, TAILLE_DATE - 1);

    printf("Équipement %d modifié avec succès.\n", id);
    return 1;
}

int supprimerEquipement(Inventaire *inv) {
    char buf[16];
    printf("ID de l'équipement à supprimer : ");
    lireLigne(buf, sizeof(buf));
    int id = atoi(buf);

    int idx = trouverIndexParId(inv, id);
    if (idx == -1) {
        printf("Aucun équipement avec l'ID %d.\n", id);
        return 0;
    }

    for (int i = idx; i < inv->nombre - 1; i++) {
        inv->liste[i] = inv->liste[i + 1];
    }
    inv->nombre--;
    printf("Équipement %d supprimé avec succès.\n", id);
    return 1;
}

void afficherEquipement(const Equipement *e) {
    printf("ID: %-4d | Nom: %-15s | IP: %-15s | MAC: %-17s | Lieu: %-15s | Date: %s\n",
           e->id, e->nom, e->ip, e->mac, e->localisation, e->date_ajout);
}

void afficherTous(const Inventaire *inv) {
    if (inv->nombre == 0) {
        printf("Aucun équipement enregistré.\n");
        return;
    }
    printf("\n=== Liste des équipements (%d) ===\n", inv->nombre);
    for (int i = 0; i < inv->nombre; i++) {
        afficherEquipement(&inv->liste[i]);
    }
}

void rechercherEquipement(Inventaire *inv) {
    char critere[TAILLE_LOC];
    printf("Rechercher (ID, nom, IP, MAC ou localisation) : ");
    lireLigne(critere, TAILLE_LOC);

    int idAsInt = atoi(critere);
    int trouve = 0;

    for (int i = 0; i < inv->nombre; i++) {
        Equipement *e = &inv->liste[i];
        if (e->id == idAsInt ||
            strstr(e->nom, critere) ||
            strstr(e->ip, critere) ||
            strstr(e->mac, critere) ||
            strstr(e->localisation, critere)) {
            afficherEquipement(e);
            trouve = 1;
        }
    }

    if (!trouve) {
        printf("Aucun résultat pour \"%s\".\n", critere);
    }
}
