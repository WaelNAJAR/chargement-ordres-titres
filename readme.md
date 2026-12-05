# Chargement d'ordres sur titres avec contrôle qualité

![pipeline](pipeline.png)

Projet personnel sur **données entièrement fictives**, réalisé pour comprendre et reproduire un cas courant en ETL bancaire : charger un fichier d'ordres de bourse en base, en rejetant et en traçant les lignes invalides.

**Outils :** Apache Hop 2.x, MySQL 8.0, SQL (vue et procédure stockée), Git.

## But

Un fichier XML d'ordres (achats et ventes de titres) arrive avec des erreurs. Le pipeline :

1. lit le fichier ;
2. rejette les lignes invalides et les trace dans un fichier ;
3. supprime les doublons et les trace aussi ;
4. charge les lignes propres dans MySQL ;
5. peut être relancé sans erreur ni doublon (chargement rejouable).

Une vue SQL calcule ensuite la **position nette** de chaque client sur chaque titre (achats moins ventes).

## Contenu du dépôt

| Fichier | Rôle |
|---|---|
| `ordres.xml` | 40 ordres fictifs, avec des erreurs volontaires |
| `base.sql` | Crée la base `titres`, la table `ordres`, la vue `positions` et la procédure `positions_client` |
| `charger_ordres.hpl` | Le pipeline Apache Hop |
| `project-config.json` | Configuration du projet Hop |
| `guide.md` | Notes de travail |

## Le pipeline

```
ordres.xml → Get data from XML → Filter rows → Sort rows → Unique rows → Insert / update → table ordres
                                      ↓                         ↓
                                  rejets.txt               doublons.txt
```

- **Get data from XML** : chaque balise `<ordre>` devient une ligne (Loop XPath `/ordres/ordre`). Le champ `date` est converti en vrai type date (`yyyy-MM-dd`).
- **Filter rows** : une ligne est conservée si le client n'est pas vide, si `quantite` > 0, si `prix` > 0 et si `sens` vaut `ACHAT` ou `VENTE`. Les autres vont dans `rejets`.
- **Sort rows** puis **Unique rows** : tri sur `id` pour que les doublons soient voisins, puis dédoublonnage sur la clé primaire. Les doublons vont dans `doublons`.
- **Insert / update** : clé de recherche `id`. Une ligne existante est mise à jour, une nouvelle est insérée.

## Résultats

| Étape | Lignes |
|---|---|
| Lues dans le fichier | 40 |
| Rejetées (quantité négative, prix à 0, client vide, sens inconnu) | 4 |
| Doublon sur `id` | 1 |
| **Chargées en base** | **35** |

Le contrôle de cohérence est : 40 = 4 + 1 + 35. Aucune ligne ne disparaît sans trace.

**Rejouabilité.** Une première version avec *Table output* échouait au second lancement (clé primaire dupliquée). Avec *Insert / update*, le pipeline peut être relancé plusieurs fois : la table reste à 35 lignes.

## Utilisation

1. Installer MySQL 8.0 et le driver JDBC `mysql-connector-j` dans le dossier `lib` de Hop.
2. Créer la base : `mysql -u root -p < base.sql`
3. Dans Hop, ouvrir le dossier comme projet et créer une connexion relationnelle MySQL nommée `mysql_titres` (base `titres`). Le fichier de connexion n'est pas versionné, car il contient un mot de passe.
4. Lancer `charger_ordres.hpl`.
5. Vérifier :

```sql
SELECT COUNT(*) FROM ordres;      -- 35
SELECT * FROM positions;          -- positions nettes par client et par titre
CALL positions_client('C001');    -- positions d'un client
```

## Limites et pistes d'amélioration

- Les données sont fictives et le volume est petit. Aucune notion de performance ni de reprise sur incident n'est traitée.
- Quand un doublon apparaît, le pipeline garde la première ligne rencontrée. En vrai, le métier devrait préciser quelle version fait foi.
- Les positions négatives (vente supérieure aux achats) ne déclenchent aucune alerte. C'est un contrôle à ajouter.
- Le chemin des fichiers et les paramètres de connexion pourraient passer en variables Hop.
- À faire : reproduire le même traitement avec Pentaho PDI, et le planifier avec un workflow.