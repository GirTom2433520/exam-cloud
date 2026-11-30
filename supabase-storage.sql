-- =====================================================================================
-- Billet 31 - Politiques de stockage Supabase (l'equivalent, chez Supabase, de storage.rules)
-- A executer dans : Supabase Dashboard > SQL Editor > Run
-- =====================================================================================
--
-- CE FICHIER EST A ECRIRE. Rien n'est fourni : a vous de produire le SQL, par le moyen que
-- vous voulez, puis de l'executer dans SQL Editor.
--
-- Prerequis cote console : Authentication > Sign In / Providers > Third-Party Auth
--                          > Add provider > Firebase, avec l'ID de votre projet Firebase.
--
-- Ce que le code de l'application attend de ce script :
--
--   1. Un bucket nomme exactement "profile-photos" (voir PROFILE_PHOTOS_BUCKET dans
--      src/supabase/config.ts), PRIVE : aucune URL publique ne doit fonctionner, puisque
--      l'affichage passe par une URL signee (createSignedUrl).
--   2. Une limite de 2 Mo par fichier et les images seulement, pour rester coherent avec
--      la validation de src/services/profile-photo.ts (MAX_BYTES, ALLOWED_TYPES).
--   3. Des politiques qui isolent les utilisateurs les uns des autres : chacun ne peut lire,
--      ajouter, remplacer et effacer que les fichiers de SON dossier. Le chemin utilise par
--      l'application est "<uid>/avatar" (voir cheminPhoto dans profile-photo.ts), donc le
--      premier segment du chemin est l'UID de l'utilisateur.
--   4. L'UID en question est celui du jeton Firebase verifie par Third-Party Auth : les
--      politiques doivent le lire dans le jeton, et refuser un jeton qui ne vient pas de
--      VOTRE projet Firebase.
--
-- Verification : une fois connecte dans l'application, le televersement d'une photo doit
-- reussir, et la photo doit s'afficher. Un echec "new row violates row-level security
-- policy" signifie que les politiques ne reconnaissent pas l'utilisateur.


-- Votre script a partir d'ici :
--
-- Notes :
--  * Un UID Firebase n'est pas un UUID : on lit donc auth.jwt()->>'sub' (texte) et JAMAIS
--    auth.uid(), qui tenterait une conversion en uuid et echouerait.
--  * Les jetons Firebase n'ont pas de claim "role" : la requete arrive avec le role "anon".
--    Les politiques s'appliquent donc a "public" (tous les roles) et c'est la verification
--    de l'emetteur (iss), de l'audience (aud) et de l'UID qui fait la securite.


-- 1 et 2. Bucket prive, 2 Mo maximum, images seulement --------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'profile-photos',
  'profile-photos',
  false,
  2097152, -- 2 Mo = 2 * 1024 * 1024, comme MAX_BYTES
  array['image/png', 'image/jpeg', 'image/webp', 'image/gif'] -- comme ALLOWED_TYPES
)
on conflict (id) do update set
  public             = excluded.public,
  file_size_limit    = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;


-- 4. Le jeton vient-il de NOTRE projet Firebase ? --------------------------------------
create or replace function public.est_jeton_firebase_exam_cloud()
returns boolean
language sql
stable
as $$
  select coalesce(
       auth.jwt()->>'iss' = 'https://securetoken.google.com/exam-cloud-7019a'
   and auth.jwt()->>'aud' = 'exam-cloud-7019a'
   and coalesce(auth.jwt()->>'sub', '') <> '',
    false
  );
$$;


-- 3. Chacun ne touche qu'a son dossier "<uid>/..." --------------------------------------
drop policy if exists "profile_photos_select_own" on storage.objects;
drop policy if exists "profile_photos_insert_own" on storage.objects;
drop policy if exists "profile_photos_update_own" on storage.objects;
drop policy if exists "profile_photos_delete_own" on storage.objects;

create policy "profile_photos_select_own"
  on storage.objects for select
  to public
  using (
    bucket_id = 'profile-photos'
    and public.est_jeton_firebase_exam_cloud()
    and (storage.foldername(name))[1] = auth.jwt()->>'sub'
  );

create policy "profile_photos_insert_own"
  on storage.objects for insert
  to public
  with check (
    bucket_id = 'profile-photos'
    and public.est_jeton_firebase_exam_cloud()
    and (storage.foldername(name))[1] = auth.jwt()->>'sub'
  );

-- upsert (remplacement de la photo) = lecture + mise a jour : il faut aussi UPDATE.
create policy "profile_photos_update_own"
  on storage.objects for update
  to public
  using (
    bucket_id = 'profile-photos'
    and public.est_jeton_firebase_exam_cloud()
    and (storage.foldername(name))[1] = auth.jwt()->>'sub'
  )
  with check (
    bucket_id = 'profile-photos'
    and public.est_jeton_firebase_exam_cloud()
    and (storage.foldername(name))[1] = auth.jwt()->>'sub'
  );

create policy "profile_photos_delete_own"
  on storage.objects for delete
  to public
  using (
    bucket_id = 'profile-photos'
    and public.est_jeton_firebase_exam_cloud()
    and (storage.foldername(name))[1] = auth.jwt()->>'sub'
  );
