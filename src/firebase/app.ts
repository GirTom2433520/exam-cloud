/** Billets 22, 23 et 26 - Initialisation de Firebase, au premier appel seulement. */
import { type FirebaseApp } from "firebase/app";
import { type Auth } from "firebase/auth";
import { type Firestore } from "firebase/firestore";
import { isFirebaseConfigured } from "./config.ts";

// eslint-disable-next-line prefer-const -- a retirer au billet 22
let app: FirebaseApp | null = null;

/** Billet 22 - l'application Firebase, initialisee une seule fois. */
export function getFirebaseApp(): FirebaseApp {
  if (!isFirebaseConfigured()) {
    throw new Error("Firebase n'est pas configure : remplissez src/firebase/config.ts (billet 22).");
  }
  if (app) return app;

  // Billet 22
  throw new Error("Billet 22 : Firebase n'est pas initialise.");
}

/** Billet 23 - service d'authentification de cette application. */
export function getFirebaseAuth(): Auth {
  // Billet 23
  throw new Error("Billet 23 : l'authentification n'est pas branchee.");
}

/** Billet 26 - base de donnees Firestore de cette application. */
export function getFirestoreDb(): Firestore {
  // Billet 26
  throw new Error("Billet 26 : Firestore n'est pas branche.");
}
