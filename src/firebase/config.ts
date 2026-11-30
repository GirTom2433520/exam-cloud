/**
 * Billet 22 - Configuration Firebase. Console Firebase > Parametres du projet >
 * Vos applications > Web (</>) : coller ici les valeurs affichees.
 */
export const firebaseConfig = {
  apiKey:            "AIzaSyAh07iEjytuWMC5gBoGGf5u6iSBs5E_osw",
  authDomain:        "exam-cloud-7019a.firebaseapp.com",
  projectId:         "exam-cloud-7019a",
  storageBucket:     "exam-cloud-7019a.firebasestorage.app",
  messagingSenderId: "229845228853",
  appId:             "1:229845228853:web:87bec84f61fda73141407c"
};

/** Faux tant que la configuration est vide : l'application reste alors 100 % locale. */
export function isFirebaseConfigured(): boolean {
  return firebaseConfig.apiKey !== "";
}
