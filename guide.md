# Mini-projet : chargement d'opérations sur titres

Données entièrement fictives.

1. Exécuter `base.sql` dans MySQL.
2. Dans Pentaho (Spoon), créer une transformation :
   - **Get data from XML** : fichier `ordres.xml`, boucle sur `/ordres/ordre`.
   - **Filter rows** : client non vide, quantite > 0, prix > 0, sens = ACHAT ou VENTE.
   - Lignes refusées : **Text file output** vers `rejets.csv`.
   - Lignes valides : **Sort rows** sur id, puis **Unique rows** sur id. Relier la sortie des doublons à un fichier `doublons.csv`.
   - **Table output** : table `ordres` (associer le champ `date` à `date_ordre`).
3. Contrôler : 40 lignes lues, 4 rejets, 1 doublon, 35 lignes chargées.
4. Tester : `SELECT * FROM positions;` puis `CALL positions_client('C001');`
5. Créer un job qui lance la transformation, puis l'exécuter sous Linux avec `kitchen.sh`.

Les positions peuvent être négatives, car les données sont tirées au hasard.
