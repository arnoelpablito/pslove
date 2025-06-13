// index.js – version Node 20 / firebase-functions v4.x

const { beforeUserCreated } = require("firebase-functions/v2/identity");
const functions = require("firebase-functions"); // juste pour les erreurs HTTPS

const ALLOWED_DOMAIN = "@psl.eu";

// Bloque toute adresse hors domaine universitaire
exports.checkUniversityEmail = beforeUserCreated((event) => {
  const email = (event.data.email || "").toLowerCase();

  if (!email.endsWith(ALLOWED_DOMAIN)) {
    // ↱  classe d’erreur prise dans firebase-functions
    throw new functions.https.HttpsError(
      "invalid-argument",
      `Seules les adresses ${ALLOWED_DOMAIN} sont autorisées.`
    );
  }
  // rien à retourner : la création est autorisée
});
