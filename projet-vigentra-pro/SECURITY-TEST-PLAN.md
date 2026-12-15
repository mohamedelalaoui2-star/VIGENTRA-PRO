# VIGENTRA PRO — tests de sécurité avant mise en production

## Bloquant constaté dans le schéma versionné

Dans `supabase.sql`, la politique `profiles update self safe` permet à tout utilisateur authentifié de mettre à jour sa propre ligne de profil. La condition RLS vérifie seulement `id = auth.uid()`, et ne limite pas les colonnes modifiables. Un utilisateur pourrait donc tenter de modifier son propre rôle en `manager`. Le commentaire disant que les utilisateurs ne peuvent pas modifier leur rôle est contradictoire avec la politique SQL.

Correctif proposé dans `SECURITY-HARDENING-PROPOSAL.sql` : supprimer cette politique et réserver les mises à jour de profil au responsable. Ce correctif n'a PAS été appliqué à la base distante.

## Écart entre dépôt et base distante

Les politiques du projet Supabase actuellement consulté portent notamment sur des tables comme `agents` avec `user_id`, `auth_user_id` et une fonction de propriétaire d'espace de travail. Le fichier `supabase.sql` versionné décrit plutôt `profiles`, `agents.profile_id`, `sites`, `shifts`, `time_entries` et `invoices`. Il existe donc un écart de schéma à résoudre avant d'appliquer une migration : ne pas exécuter le SQL du schéma minimal sur la base distante sans une comparaison complète.

## Tests négatifs obligatoires

- Agent A ne peut pas lire, modifier ou supprimer les données privées de l'agent B.
- Agent A ne peut pas s'attribuer le rôle responsable.
- Agent ne peut pas créer ou modifier une vacation s'il n'a pas le droit correspondant.
- Agent ne peut pas modifier le propriétaire d'une ligne pour contourner les règles RLS.
- Agent ne peut pas accéder aux factures ni aux charges d'entreprise si elles sont réservées au responsable.
- Déconnexion, session expirée et erreurs réseau n'exposent pas de données en cache.
- Les requêtes directes Supabase sont testées, pas seulement l'interface.

## Tests fonctionnels

- Créer, modifier et affecter une vacation.
- Vérifier les vacations qui traversent minuit.
- Détecter les vacations sans agent et les chevauchements.
- Vérifier les qualifications exigées pour un poste.
- Exporter le planning CSV puis contrôler les accents et les champs.
- Tester l'impression PDF sur Safari iPhone et le partage.
- Sauvegarder puis restaurer les données dans un environnement isolé.

## Règle de déploiement

Aucun changement n'est fusionné vers `main` ni appliqué à Supabase avant revue du diff, validation sur un environnement de test et vérification des résultats. Les secrets Supabase ne doivent jamais être ajoutés au dépôt.
