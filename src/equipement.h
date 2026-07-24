#ifndef EQUIPEMENT_H
#define EQUIPEMENT_H

#define MAX_EQUIP    500
#define TAILLE_NOM   50
#define TAILLE_IP    16
#define TAILLE_MAC   18
#define TAILLE_LOC   100
#define TAILLE_DATE  11

typedef struct {
    int  id;
    char nom[TAILLE_NOM];
    char ip[TAILLE_IP];
    char mac[TAILLE_MAC];
    char localisation[TAILLE_LOC];
    char date_ajout[TAILLE_DATE];
} Equipement;

typedef struct {
    Equipement liste[MAX_EQUIP];
    int nombre;
} Inventaire;

void initInventaire(Inventaire *inv);
int  genererNouvelId(const Inventaire *inv);
int  ajouterEquipement(Inventaire *inv);
int  modifierEquipement(Inventaire *inv);
int  supprimerEquipement(Inventaire *inv);
void rechercherEquipement(Inventaire *inv);
void afficherEquipement(const Equipement *e);
void afficherTous(const Inventaire *inv);

#endif /* EQUIPEMENT_H */
