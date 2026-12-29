"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
exports.cutOffBilling = exports.processAdminRequest = exports.publishCommunityStats = exports.pruneSharedKhatms = exports.pruneUsageCounters = void 0;
const functions = __importStar(require("firebase-functions"));
const admin = __importStar(require("firebase-admin"));
const firestore_1 = require("firebase-functions/v2/firestore");
const pubsub_1 = require("firebase-functions/v2/pubsub");
admin.initializeApp();
/** Days of per-day usage counters to keep. All-time totals are never pruned. */
const USAGE_RETENTION_DAYS = 400;
/**
 * Trims the per-day usage tree.
 *
 * The dashboard never looks back further than a month, but the tree gains a
 * node every day and nothing else would ever remove one. All-time totals live
 * under `usage/totals` and are unaffected.
 */
exports.pruneUsageCounters = functions.scheduler.onSchedule({ schedule: "every day 04:00", timeZone: "UTC" }, async () => {
    const cutoff = new Date();
    cutoff.setUTCDate(cutoff.getUTCDate() - USAGE_RETENTION_DAYS);
    const cutoffKey = cutoff.toISOString().slice(0, 10);
    const dailyRef = admin.database().ref("usage/daily");
    const stale = await dailyRef
        .orderByKey()
        .endBefore(cutoffKey)
        .once("value");
    const removals = {};
    stale.forEach((child) => {
        if (child.key)
            removals[child.key] = null;
        return false;
    });
    const count = Object.keys(removals).length;
    if (count === 0) {
        console.log("No usage buckets older than " + cutoffKey);
        return;
    }
    await dailyRef.update(removals);
    console.log(`Pruned ${count} usage buckets older than ${cutoffKey}`);
});
/** Days a shared khatm is kept after anyone last changed it. The privacy
 * policy (`web/privacy.html`) promises this number. */
const SHARED_KHATM_RETENTION_DAYS = 180;
/**
 * Deletes shared khatms (Khatm Together, docs/SHARED_KHATM.md) nobody has
 * touched in a long while.
 *
 * They hold names people typed, and nobody signs in for them, so no account
 * deletion ever reaches them: without this they would be kept for good.
 */
exports.pruneSharedKhatms = functions.scheduler.onSchedule({ schedule: "every day 04:30", timeZone: "UTC" }, async () => {
    const cutoff = admin.firestore.Timestamp.fromMillis(Date.now() - SHARED_KHATM_RETENTION_DAYS * 24 * 60 * 60 * 1000);
    const stale = await admin.firestore()
        .collection("shared_khatms")
        .where("updatedAt", "<", cutoff)
        .limit(500)
        .get();
    // With the organizer's proof beside each, which a plain delete leaves.
    for (const doc of stale.docs) {
        await admin.firestore().recursiveDelete(doc.ref);
    }
    console.log(`Pruned ${stale.size} shared khatms`);
});
/** Where the public community summary is published. `database.rules.json`
 * makes exactly this node world-readable and client-unwritable. */
const COMMUNITY_PATH = "public/community";
/** How many days the "this week" figures and the sparkline cover. */
const COMMUNITY_WINDOW_DAYS = 7;
/** How many zikrs the "most recited this week" list carries. */
const COMMUNITY_TOP_COUNT = 5;
/** A zikr needs at least this many opens in the window to be listed, so a
 * list padded out by one person's reading is never shown as "the
 * community's". */
const COMMUNITY_TOP_MIN = 3;
/** The completion counter key suffix, see AnalyticsService.zikrCompleted. */
const DONE_SUFFIX = "~done";
function sumCounters(counters, predicate) {
    if (!counters)
        return 0;
    let total = 0;
    for (const [key, value] of Object.entries(counters)) {
        if (typeof value === "number" && predicate(key))
            total += value;
    }
    return total;
}
function dayKey(date) {
    return date.toISOString().slice(0, 10);
}
/**
 * Rolls the admin-only usage counters up into one small, public summary
 * (about 1-2KB) that every client can afford to fetch. The figures shown are
 * zikr *opens* (`o`) - the same counts the usage dashboard ranks by;
 * completions (`c`) are published alongside for reference only.
 *
 * The raw `usage` tree is far too big for every client to read, and letting
 * clients read it at all would expose per-feature numbers nobody opted in to
 * publishing. Clients instead read only `public/community`, at most a few
 * times a day (see CommunityStatsService), so 10k daily readers cost ~20MB
 * of Realtime Database download a day and no Firestore reads at all.
 *
 * Day buckets are keyed by each device's *local* date, so "today" in UTC can
 * already have a few entries for tomorrow from readers east of UTC; the
 * window runs up to and including tomorrow to catch them.
 */
exports.publishCommunityStats = functions.scheduler.onSchedule({ schedule: "every 60 minutes", timeZone: "UTC" }, async () => {
    const db = admin.database();
    const now = new Date();
    const dayKeys = [];
    for (let offset = COMMUNITY_WINDOW_DAYS - 1; offset >= -1; offset--) {
        const day = new Date(now);
        day.setUTCDate(day.getUTCDate() - offset);
        dayKeys.push(dayKey(day));
    }
    const dailyZikr = await Promise.all(dayKeys.map(async (key) => {
        const snapshot = await db.ref(`usage/daily/${key}/zikr`).once("value");
        return { key, counters: snapshot.val() };
    }));
    // Tomorrow's handful of early entries are folded into today rather than
    // shown as a day of their own.
    const tomorrow = dailyZikr.pop();
    const today = dailyZikr[dailyZikr.length - 1];
    if (tomorrow?.counters && today) {
        today.counters = { ...(today.counters ?? {}) };
        for (const [key, value] of Object.entries(tomorrow.counters)) {
            today.counters[key] = (today.counters[key] ?? 0) + value;
        }
    }
    const isDone = (key) => key.endsWith(DONE_SUFFIX);
    const isOpen = (key) => !key.endsWith(DONE_SUFFIX);
    const days = dailyZikr.map(({ key, counters }) => ({
        d: key,
        c: sumCounters(counters, isDone),
        o: sumCounters(counters, isOpen),
    }));
    // Ranked by opens, the same numbers the usage dashboard ranks by: every
    // entry point counts an open exactly once, whereas a completion depends
    // on a reading heuristic that has already had to be revised once.
    const weeklyByZikr = {};
    for (const { counters } of dailyZikr) {
        if (!counters)
            continue;
        for (const [key, value] of Object.entries(counters)) {
            if (!isOpen(key) || typeof value !== "number")
                continue;
            weeklyByZikr[key] = (weeklyByZikr[key] ?? 0) + value;
        }
    }
    const topUids = Object.entries(weeklyByZikr)
        .filter(([, count]) => count >= COMMUNITY_TOP_MIN)
        .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
        .slice(0, COMMUNITY_TOP_COUNT);
    const top = await Promise.all(topUids.map(async ([uid, count]) => {
        const label = await db.ref(`usage/labels/zikr/${uid}`).once("value");
        const title = typeof label.val() === "string" ? label.val() : uid;
        return { uid, title, o: count };
    }));
    const totals = await db.ref("usage/totals/zikr").once("value");
    const totalCounters = totals.val();
    const summary = {
        v: 1,
        updatedAt: now.getTime(),
        week: {
            c: days.reduce((sum, day) => sum + day.c, 0),
            o: days.reduce((sum, day) => sum + day.o, 0),
        },
        allTime: {
            c: sumCounters(totalCounters, isDone),
            o: sumCounters(totalCounters, isOpen),
        },
        days,
        top,
    };
    await db.ref(COMMUNITY_PATH).set(summary);
    console.log(`Published community stats: ${summary.week.o} recitations this week`);
});
// ---------------------------------------------------------------------------
// Admin access, managed from the app by a super admin.
//
// Admin rights are Firebase Auth custom claims: `admin: true` opens the admin
// tools and the admin-only Firestore and Realtime Database rules, and
// `superAdmin: true` additionally opens "Manage Admins". Claims can only be
// set with the Admin SDK, so the app never sets them itself: a super admin's
// app files a request in `admin_requests` (firestore.rules lets only a super
// admin create one, in a fixed shape), and processAdminRequest below carries
// it out and writes back the outcome for the app to show.
//
// `admins/{uid}` mirrors who holds a claim, so the app can list them - claims
// themselves cannot be queried. Only this file and setAdmin.js write it.
//
// Super admin is never granted or taken away from the app, only with
// `node setAdmin.js <email> --super`, so no one can lock the owner out or
// make themselves a super admin from a phone.
// ---------------------------------------------------------------------------
const ADMIN_REQUESTS = "admin_requests";
const ADMIN_REGISTRY = "admins";
class AdminRequestError extends Error {
}
function isSuperAdmin(claims) {
    return claims?.superAdmin === true;
}
function holdsAdmin(claims) {
    return claims?.admin === true || isSuperAdmin(claims);
}
/** The registry entry for [user], as `admins/{uid}` stores it. */
function registryEntry(user) {
    return {
        email: user.email ?? "",
        displayName: user.displayName ?? "",
        superAdmin: isSuperAdmin(user.customClaims),
    };
}
async function grantAdmin(email, requester) {
    let target;
    try {
        target = await admin.auth().getUserByEmail(email);
    }
    catch (error) {
        if (error.code === "auth/user-not-found") {
            throw new AdminRequestError(`No one has signed in to the app as ${email} yet. Ask them to sign ` +
                "in once, then add them again.");
        }
        if (error.code === "auth/invalid-email") {
            throw new AdminRequestError(`${email} is not a valid email address.`);
        }
        throw error;
    }
    const claims = target.customClaims ?? {};
    if (holdsAdmin(claims)) {
        // Already an admin (perhaps from before the registry): make sure the
        // list shows them, and say so rather than fail.
        await admin
            .firestore()
            .collection(ADMIN_REGISTRY)
            .doc(target.uid)
            .set(registryEntry(target), { merge: true });
        return `${email} is already an admin.`;
    }
    await admin.auth().setCustomUserClaims(target.uid, { ...claims, admin: true });
    await admin
        .firestore()
        .collection(ADMIN_REGISTRY)
        .doc(target.uid)
        .set({
        ...registryEntry(target),
        superAdmin: false,
        grantedBy: requester.email ?? requester.uid,
        grantedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return `${email} is now an admin. They get the admin tools the next time ` +
        "they open the app.";
}
async function revokeAdmin(uid, requester) {
    if (uid === requester.uid) {
        throw new AdminRequestError("You can't remove your own access.");
    }
    const registryDoc = admin.firestore().collection(ADMIN_REGISTRY).doc(uid);
    let target;
    try {
        target = await admin.auth().getUser(uid);
    }
    catch (error) {
        if (error.code === "auth/user-not-found") {
            // The account was deleted: only the list entry is left to clear.
            await registryDoc.delete();
            return "That account no longer exists; removed it from the list.";
        }
        throw error;
    }
    const claims = { ...(target.customClaims ?? {}) };
    if (isSuperAdmin(claims)) {
        throw new AdminRequestError("A super admin can't be removed from the app. Use setAdmin.js.");
    }
    delete claims.admin;
    await admin.auth().setCustomUserClaims(target.uid, claims);
    await registryDoc.delete();
    const who = target.email || target.uid;
    return `${who} is no longer an admin. Their admin access ends within an ` +
        "hour, when their sign-in next refreshes.";
}
/** Rebuilds `admins` from the claims every account actually holds, so admins
 * made before the registry existed (or by hand) show up, and anyone whose
 * claim was removed elsewhere drops off. */
async function syncAdminRegistry() {
    const holders = new Map();
    let pageToken;
    do {
        const page = await admin.auth().listUsers(1000, pageToken);
        for (const user of page.users) {
            if (holdsAdmin(user.customClaims))
                holders.set(user.uid, user);
        }
        pageToken = page.pageToken;
    } while (pageToken);
    const registry = admin.firestore().collection(ADMIN_REGISTRY);
    const existing = await registry.get();
    const batch = admin.firestore().batch();
    let removed = 0;
    for (const doc of existing.docs) {
        if (!holders.has(doc.id)) {
            batch.delete(doc.ref);
            removed++;
        }
    }
    for (const [uid, user] of holders) {
        batch.set(registry.doc(uid), registryEntry(user), { merge: true });
    }
    await batch.commit();
    return `Found ${holders.size} admin${holders.size === 1 ? "" : "s"}` +
        (removed > 0 ? `; removed ${removed} who no longer had access.` : ".");
}
/** At most this many accounts come back from one search. */
const SEARCH_LIMIT = 20;
/**
 * Accounts whose email or name contains [query] (any case), for the
 * "Add admin" picker, so a super admin needn't type a whole email address.
 * Auth has no text search, so this walks every account - a few thousand, a
 * second or two. Best matches first: the exact email, then an email or a
 * word of the name that starts with the query, then any other match.
 */
async function searchUsers(query) {
    const needle = query.trim().toLowerCase();
    if (needle.length < 2) {
        throw new AdminRequestError("Type at least two letters to search.");
    }
    const found = [];
    let pageToken;
    do {
        const page = await admin.auth().listUsers(1000, pageToken);
        for (const user of page.users) {
            const email = (user.email ?? "").toLowerCase();
            const name = (user.displayName ?? "").toLowerCase();
            if (!email.includes(needle) && !name.includes(needle))
                continue;
            const rank = email === needle ? 0 :
                email.startsWith(needle) ||
                    name.split(/\s+/).some((word) => word.startsWith(needle)) ? 1 : 2;
            found.push({
                rank,
                match: {
                    uid: user.uid,
                    email: user.email ?? "",
                    displayName: user.displayName ?? "",
                    admin: holdsAdmin(user.customClaims),
                },
            });
        }
        pageToken = page.pageToken;
    } while (pageToken);
    found.sort((a, b) => a.rank - b.rank ||
        a.match.email.localeCompare(b.match.email));
    return {
        matches: found.slice(0, SEARCH_LIMIT).map((entry) => entry.match),
        total: found.length,
    };
}
/**
 * Carries out one request filed from the app's "Manage Admins" screen and
 * records the outcome on the request (`status` `done` or `error`, and a
 * `message` the app shows).
 *
 * firestore.rules already lets only a super admin file a request, under
 * their own uid; the claim is checked again here against the account itself,
 * so a token minted before the super admin claim was removed can't be used.
 */
exports.processAdminRequest = (0, firestore_1.onDocumentCreated)(`${ADMIN_REQUESTS}/{requestId}`, async (event) => {
    const snapshot = event.data;
    if (!snapshot)
        return;
    const request = snapshot.data();
    const finish = (status, message, extra = {}) => snapshot.ref.update({
        ...extra,
        status,
        message,
        finishedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    try {
        const requester = await admin.auth().getUser(String(request.requestedBy ?? ""));
        if (!isSuperAdmin(requester.customClaims)) {
            throw new AdminRequestError("Only a super admin can manage admins.");
        }
        if (request.action === "search") {
            // Not logged with the query or the results: they name other people.
            // The app deletes the request once it has read them.
            const { matches, total } = await searchUsers(String(request.query ?? ""));
            await finish("done", total === 0 ? "No one found." :
                total > matches.length ?
                    `Showing ${matches.length} of ${total}; type more to narrow.` :
                    `${total} found.`, { results: matches });
            return;
        }
        let message;
        switch (request.action) {
            case "grant":
                message = await grantAdmin(String(request.email ?? "").trim().toLowerCase(), requester);
                break;
            case "revoke":
                message = await revokeAdmin(String(request.uid ?? ""), requester);
                break;
            case "sync":
                message = await syncAdminRegistry();
                break;
            default:
                throw new AdminRequestError(`Unknown action: ${request.action}`);
        }
        console.log(`Admin request ${event.params.requestId} (${request.action}) by ` +
            `${requester.email ?? requester.uid}: ${message}`);
        await finish("done", message);
    }
    catch (error) {
        const known = error instanceof AdminRequestError;
        console.error(`Admin request ${event.params.requestId} failed`, known ? error.message : error);
        await finish("error", known ? error.message : "Something went wrong. Try again.");
    }
});
/**
 * Takes the project off its billing account once the month's cost reaches the
 * budget, so that nothing more can be charged.
 *
 * It takes this function down too, along with every other: only the owner can
 * link billing again. Its own service account may do this one thing and no
 * other.
 */
exports.cutOffBilling = (0, pubsub_1.onMessagePublished)({
    topic: "billing-budget",
    serviceAccount: "billing-cutoff@",
    maxInstances: 1,
}, async (event) => {
    const { costAmount: cost, budgetAmount: budget } = (event.data.message.json ?? {});
    // Anything unexpected is an error to look at, never a reason to cut off.
    if (typeof cost !== "number" || typeof budget !== "number" || budget <= 0) {
        throw new Error("Not a budget notice");
    }
    if (cost < budget) {
        console.log(`Billing: ${cost} of ${budget} this month`);
        return;
    }
    const { access_token: token } = await admin.credential.applicationDefault().getAccessToken();
    const response = await fetch("https://cloudbilling.googleapis.com/v1/projects/" +
        `${process.env.GCLOUD_PROJECT}/billingInfo`, {
        method: "PUT",
        headers: {
            "Authorization": `Bearer ${token}`,
            "Content-Type": "application/json",
        },
        body: JSON.stringify({ billingAccountName: "" }),
    });
    if (!response.ok) {
        throw new Error(`Could not cut off billing: ${response.status} ${await response.text()}`);
    }
    console.warn(`Billing cut off at ${cost} of ${budget}`);
});
//# sourceMappingURL=index.js.map