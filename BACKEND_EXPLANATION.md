# Khawla’s presentation guide · UMP Scanner

## What I connected

“In the first prototype, the teacher’s QR and the list of présences lived in phone memory. My part connects both phones to Firebase. Authentication identifies each person. Firestore stores courses, séances and attendance. A Cloud Function decides whether a scan counts. The teacher’s list listens for accepted records.”

The original scanner, location quality checks, QR display, blue Material screens and PDF service are still part of the flow. The counter test and local session checks did not represent a real two-device class.

## Follow one student through the app

1. **Authentification.** Firebase checks the email and password and restores the session after restart. The app never stores a password in Firestore. In lib/auth.dart, AuthGate listens for login changes and then reads the profile by UID, the unique account identifier.
2. **Autorisation.** A new account can activate only a student profile with no group. A trusted administrator checks the roster and assigns the group. Only that administrator can grant enseignant status. Choosing a screen gives no backend rights.
3. **Séance.** The teacher chooses a cours and stands in the classroom. The server checks ownership and saves the teacher’s position, radius and end time. It gives only the teacher a random QR value. Reloading during the same interval returns the same value. A new one is issued on request after expiry, up to 15 seconds per code. If the screen is closed, renewal pauses. Old codes still expire.
4. **Validation.** Aya’s scanner reads the identifier and token. LocationService requests a recent GPS fix. The function checks the signed-in UID, rôle, groupe, session, QR and previous attendance. The Haversine formula estimates metres between two points on Earth. A position exactly on the boundary is allowed. The server does not save student coordinates.
5. **Transaction.** Two scans can arrive together. Both target one document named from the séance and UID. Firestore checks that what we read is still current and retries conflicting work. Only one create can succeed. The timestamp comes from Firestore. A stop or QR change during validation also changes a document read by the transaction.
6. **Historique.** The student sees personal records. The teacher sees a count, list and PDF for their session. This count is not an absence rate. We do not store a complete class roster.

## Collections in the default Firestore database

| Path | Important fields | Client reads |
|---|---|---|
| users/{uid} | role, optional name, group for student or groups array for teacher, created for self-registration | Own profile only |
| courses/{autoId} | teacher UID, module, group, archived, created | Owner or same student group |
| sessions/{autoId} | teacher, course ID, module, group, lat, lng, radius in metres, started, end, active, optional stopped | Owner only |
| tokens/{sessionId} | value, until in epoch milliseconds | None |
| attendance/{sessionId}_{uid} | student UID, name or UID, teacher UID, session ID, module, group, time | That student or owning teacher |

Users share a collection because they use the same login. A group is a case-sensitive string. A course links one module to one group. Attendance copies the module and group so history survives archiving. Dates except token expiry are Firestore timestamps. Expired sessions may still have active=true. Both active and the deadline must pass validation. Archived courses cannot start new sessions. Stop a running session explicitly.

## Questions the professor may ask

**Why both rules and functions?** Rules deny all direct client writes. The Admin SDK inside functions bypasses rules, so functions/index.js also checks every operation. Queries include ownership filters because Firestore rules cannot hide individual rows from a broad query.

**Can someone cheat?** A forwarded photo can work briefly. GPS comes from a device and can be spoofed, including the teacher’s location. Neither proves physical presence. Poor indoor reception or network delay can also reject honest scans. Retry with a fresh QR. A larger radius reduces precision.

**What would you improve for production?** Verify university identities, enforce App Check and rate limits, define data retention, restrict administrator access, review offline caching on shared phones and test real device behaviour. A student changing groups keeps personal history. Removing a teacher group blocks new sessions for it but does not revoke historical ownership.

## Présentation orale de Khawla (une minute)

« Mon travail consiste à relier les écrans de mes coéquipiers à Firebase. Après la connexion, Authentication fournit un identifiant unique. Avec cet identifiant, Firestore retrouve le rôle et le groupe. Un étudiant ne peut donc pas se déclarer enseignant en modifiant son écran.

Quand le professeur démarre une séance, le serveur crée un code valable au maximum quinze secondes. Lors du scan, il vérifie le groupe, la séance, la validité du code et la distance. Il utilise la position pour calculer cette distance sans enregistrer les coordonnées de l’étudiant.

Chaque présence a une clé composée de la séance et de l’identifiant étudiant. Même si deux demandes arrivent en même temps, une seule écriture réussit. Le professeur voit alors la liste se mettre à jour et peut exporter un PDF. Pour cette démonstration, la fonction tourne sur mon ordinateur avec les émulateurs Firebase. »

**Limite à expliquer** — Le GPS dépend du téléphone et peut être imprécis ou simulé. Le nombre affiché correspond aux présences validées. Pour calculer un taux d’absence, il faudrait aussi connaître l’effectif inscrit.
