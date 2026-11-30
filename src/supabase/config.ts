/**
 * Billet 31 - Configuration Supabase. Supabase > Project Settings > API : coller ici le
 * "Project URL" et la cle "publishable".
 */
export const supabaseConfig = {
  url:            "https://vyzsvviopplrewliyfcp.supabase.co",
  publishableKey: "sb_publishable__o16dRZ1lpzCnr7Py1mP7Q_TXluVjOZ"
};

/** Nom du bucket qui contient les photos de profil (cree par supabase-storage.sql). */
export const PROFILE_PHOTOS_BUCKET = "profile-photos";

/** Duree de validite des URL signees servant a afficher une photo, en secondes. */
export const SIGNED_URL_TTL = 3600;

/** Faux tant que la configuration est vide : la photo de profil est alors desactivee. */
export function isSupabaseConfigured(): boolean {
  return supabaseConfig.url !== "" && supabaseConfig.publishableKey !== "";
}
