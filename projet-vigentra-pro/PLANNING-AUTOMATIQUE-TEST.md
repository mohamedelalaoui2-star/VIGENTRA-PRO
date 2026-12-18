# Planning automatique — prototype de test

## But
Proposer des affectations d'agents aux vacations non couvertes en fonction des qualifications, de la validité de la carte professionnelle et des conflits horaires.

## Environnement
- Branche : `feature/planning-automatique-test`
- Démo : `planning-automatique-demo.html`
- Les données sont fictives et restent dans la mémoire du navigateur.
- Aucune connexion Supabase, aucune écriture en base, aucun changement de production.

## Ce que teste la démo
1. Détection des vacations non affectées.
2. Filtrage par qualification requise.
3. Vérification simulée de la validité de la carte professionnelle à la date de la vacation.
4. Détection des chevauchements.
5. Signalement indicatif d'un repos inférieur à 11 heures entre deux vacations.
6. Suggestion explicite à valider par un responsable ; aucune affectation automatique persistante.

## Scénarios de validation manuelle
- Une vacation APS ne doit pas être proposée à un agent sans qualification APS.
- Une vacation SSIAP 1 ne doit pas être proposée à un agent sans SSIAP 1.
- Un agent dont la carte est expirée à la date prévue doit être exclu.
- Un agent déjà affecté sur un horaire qui chevauche une vacation doit être exclu.
- Un agent avec un repos simulé inférieur à 11 heures doit déclencher une alerte.
- Si aucun agent ne répond aux critères, la vacation reste « À couvrir ».
- Réinitialiser doit restaurer les données fictives initiales.

## Limites
Ce prototype ne constitue pas un contrôle exhaustif du droit du travail ou de la convention collective. Les règles sur les repos, durées maximales, pauses, travail de nuit, dérogations, qualifications et contraintes contractuelles doivent être confirmées avec les règles métier de l'entreprise avant toute utilisation réelle.

## Étapes avant intégration réelle
1. Valider le comportement de la maquette.
2. Inspecter le schéma réel des tables et les politiques RLS Supabase en lecture seule.
3. Définir les règles métier et les données de qualification de référence.
4. Concevoir les changements éventuels sur une base de test isolée.
5. Tester avec deux comptes et des données fictives.
6. Faire vérifier les exports, les droits et les conflits.
7. Demander une validation explicite avant toute migration, écriture sur la base de production, fusion de branche ou déploiement.
