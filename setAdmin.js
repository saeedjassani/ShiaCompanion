// Grants or removes admin rights from the command line, with the Admin SDK.
//
// Day to day, a super admin adds and removes admins in the app ("Manage
// Admins" on Home). This script is for what the app deliberately can't do:
// making someone a super admin (the first one included) or taking that away.
//
//   node setAdmin.js <email-or-uid>                  make an admin
//   node setAdmin.js <email-or-uid> --super          make a super admin
//   node setAdmin.js <email-or-uid> --revoke         remove admin rights
//   node setAdmin.js <email-or-uid> --revoke-super   keep admin, drop super
//
// Needs serviceAccountKey.json (Firebase console > Project settings > Service
// accounts > Generate new private key) next to this file; it is gitignored.
// The person must have signed in to the app once. They see the change the
// next time they open the app.
const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

async function findUser(who) {
  return who.includes("@")
    ? admin.auth().getUserByEmail(who.trim().toLowerCase())
    : admin.auth().getUser(who);
}

async function main() {
  const [who, flag] = process.argv.slice(2);
  const flags = [undefined, "--super", "--revoke", "--revoke-super"];
  if (!who || !flags.includes(flag)) {
    console.error(
      "Usage: node setAdmin.js <email-or-uid> " +
        "[--super | --revoke | --revoke-super]"
    );
    process.exit(1);
  }

  const user = await findUser(who);
  const claims = { ...(user.customClaims || {}) };
  if (flag === "--revoke") {
    delete claims.admin;
    delete claims.superAdmin;
  } else if (flag === "--revoke-super") {
    delete claims.superAdmin;
    claims.admin = true;
  } else {
    claims.admin = true;
    if (flag === "--super") claims.superAdmin = true;
  }
  await admin.auth().setCustomUserClaims(user.uid, claims);

  // Keep the app's admin list (firestore `admins`) in step with the claims.
  const entry = admin.firestore().collection("admins").doc(user.uid);
  if (claims.admin) {
    await entry.set(
      {
        email: user.email || "",
        displayName: user.displayName || "",
        superAdmin: claims.superAdmin === true,
      },
      { merge: true }
    );
  } else {
    await entry.delete();
  }

  const role = claims.superAdmin
    ? "a super admin"
    : claims.admin
      ? "an admin"
      : "not an admin";
  console.log(`${user.email || user.uid} (${user.uid}) is now ${role}.`);
}

main().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
