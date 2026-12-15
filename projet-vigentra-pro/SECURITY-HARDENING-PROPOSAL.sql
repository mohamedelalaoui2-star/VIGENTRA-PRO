-- VIGENTRA PRO — durcissement de la politique des profils
-- À intégrer uniquement après comparaison avec le schéma de l'environnement cible.
-- Ce fichier ne doit pas être exécuté aveuglément sur la base de production.

-- IMPORTANT : l'ancienne politique "profiles update self safe" autorisait un utilisateur
-- à mettre à jour sa propre ligne entière. RLS vérifie la ligne, pas les colonnes :
-- un utilisateur pouvait donc tenter de modifier role='manager' sur son profil.
-- Cette politique est remplacée par une mise à jour réservée au responsable.

drop policy if exists "profiles update self safe" on public.profiles;
drop policy if exists "profiles manager update" on public.profiles;

create policy "profiles manager update"
on public.profiles
for update
to authenticated
using (public.is_manager())
with check (public.is_manager());

-- Après application dans un environnement de test, vérifier :
-- 1) Un compte agent ne peut pas exécuter UPDATE public.profiles SET role='manager' WHERE id=auth.uid().
-- 2) Un compte agent ne peut pas modifier full_name via UPDATE si cela exige la politique précédente.
-- 3) Un compte manager peut modifier un profil.
-- 4) Un nouvel utilisateur reste agent et ne peut pas se promouvoir.
-- 5) Les accès aux autres tables restent fonctionnels selon leurs politiques.
--
-- Ne pas exécuter tant que le schéma distant n'a pas été comparé à supabase.sql :
-- le projet Supabase existant contient des tables/politiques qui ne correspondent pas
-- exactement au schéma minimal du dépôt.
