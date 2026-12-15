# VIGENTRA PRO — audit et plan de mise à niveau

Date : 15 décembre 2026  
Branche de travail : `audit-securite-planning-pdf`  
Périmètre : dépôt GitHub VIGENTRA-PRO et projet Supabase associé.

## Résumé

Ne pas basculer l'exploitation réelle de TEA SÉCURITÉ PRIVÉE sur VIGENTRA PRO avant validation des droits, du planning, des exports et de la restauration. Le dépôt contient plusieurs versions d'application : `index.html` (socle de connexion, agents et sites) et `projet-vigentra-pro/app-v2.html` (interface plus étendue). Il faut identifier explicitement quelle version est publiée pour éviter de corriger un fichier qui n'est pas servi en production.

## Constats vérifiés

- Le README décrit connexion, agents, sites, vacations, pointages, factures, export CSV et prévisualisation de facture. Il précise que ce n'est pas un logiciel de paie ou de comptabilité certifié et que les calculs d'heures sont indicatifs.
- Le fichier racine `index.html` visible dans le dépôt présente une interface minimale avec connexion, ajout d'agents et ajout de sites ; ne pas supposer que les modules avancés sont présents dans cette version.
- Le fichier `projet-vigentra-pro/app-v2.html` contient des vues plus avancées (planning, agents, sites, pointages, qualifications, main courante, factures, charges), mais la présence du code ne prouve pas que chaque parcours fonctionne.
- Les tables du projet Supabase consulté ont RLS activée selon l'inventaire. Cela ne suffit pas à prouver que les politiques empêchent tous les accès croisés.
- Les contrôles Supabase remontent la protection contre les mots de passe compromis désactivée et cinq fonctions `SECURITY DEFINER` exécutables par les utilisateurs authentifiés. Ces fonctions semblent être utilisées dans des politiques ou parcours d'accès ; ne pas révoquer leurs droits sans analyse des dépendances et tests.
- Une vérification de sécurité sans problème critique ne remplace pas les tests fonctionnels et les tests négatifs entre comptes.

## Plan d'exécution

### P0 — Avant données réelles
1. Confirmer l'URL de production et le fichier réellement publié (GitHub Pages, Cloudflare Pages ou Vercel).
2. Faire une sauvegarde exportable de la base et des fichiers avant toute modification.
3. Activer la protection contre les mots de passe compromis dans Supabase Auth si le paramètre est disponible pour le projet.
4. Cartographier les fonctions `SECURITY DEFINER`, leurs grants, les politiques qui les appellent et les permissions API ; corriger uniquement après tests sur un environnement séparé.
5. Tester avec deux comptes distincts : directeur et agent. Vérifier qu'un agent ne peut ni lire/modifier les données d'un autre agent, ni modifier son rôle, ni accéder aux factures ou documents non autorisés.

### P1 — Planning
1. Tester création, modification, suppression et affectation d'une vacation.
2. Ajouter/valider la détection de vacation non couverte, chevauchement, indisponibilité et qualification requise.
3. Tester les vacations de nuit qui traversent minuit, pauses, heures supplémentaires et majorations avec règles métier documentées. Ne pas présenter ces calculs comme des éléments de paie certifiés.
4. Vérifier les permissions côté base, pas uniquement les filtres de l'interface.

### P1 — PDF / export
1. Vérifier que l'export CSV respecte la période sélectionnée et le périmètre du compte.
2. Implémenter ou réparer l'impression/export PDF du planning avec le logo TEA, les dates, les sites, les horaires et les agents.
3. Tester l'aperçu et le partage sur Safari iPhone avant de considérer le PDF comme opérationnel.

### P2 — Fiabilité
1. Mettre en place une procédure de sauvegarde et effectuer une restauration de test.
2. Ajouter des tests de non-régression et un journal des erreurs d'écriture.
3. Vérifier la gestion des sessions expirées et les messages d'échec réseau.
4. Préparer une semaine pilote avec données fictives avant bascule.

## Critères d'acceptation avant remplacement de BanetteOne

- Aucun accès croisé lors des tests directeur/agent.
- Création et affectation de vacations validées sur mobile.
- Conflits et vacations non couvertes signalés correctement.
- Export PDF/CSV lisible et fidèle aux filtres.
- Sauvegarde puis restauration testées.
- Calculs d'heures vérifiés sur cas simples, nuits, dimanches et jours fériés.
- Version déployée identifiée et identique à la version testée.

## Limites de cet audit

Cet audit est une inspection de fichiers et de configuration. Il n'affirme pas que tous les parcours ont été exécutés dans un navigateur. Aucun changement de schéma Supabase ni aucune modification de la branche principale n'a été appliqué dans le cadre de cet audit.
