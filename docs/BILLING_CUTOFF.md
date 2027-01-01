# The billing cut-off

`cutOffBilling` (`functions/src/index.ts`) takes the Firebase project off its
billing account once a month's cost reaches the budget. Google's own budget
alerts only send an email, and its spend caps do not cover Firestore, the
Realtime Database or Hosting.

**Status (2026-12-28): written, not deployed.** Read "Before turning it on".

## How it works

A Cloud Billing budget publishes the month's cost to the Pub/Sub topic
`billing-budget` several times a day. The function compares it with the
budget's own amount, so the limit is changed in the console, not in code. It
runs as its own service account, `billing-cutoff`, which can unlink this
project's billing and nothing else.

**It is not exact.** Google reports costs hours late, so a sudden spike can go
past the limit. What was used before the cut-off is still owed.

## What happens when it fires

The project falls back to Firebase's free Spark plan:

- every Cloud Function stops: community totals, Manage Admins, the counter
  clean-up, the 180-day deletion of shared khatms that `web/privacy.html`
  promises, and this one;
- Firestore refuses requests past the free daily limits (50,000 reads, 20,000
  writes), so sync and Khatm Together can stop until midnight Pacific;
- a product already past its free limit for the month can be off for the rest
  of it. For Hosting that means the website;
- Google warns that disabling billing may delete resources for good. Firebase
  says the data in its databases is kept, but have a copy.

## Before turning it on

1. **Move the website first** (`docs/CLOUDFLARE_HOSTING.md`). Hosting is the
   only thing that has cost money, so it is what would fire this, and the
   website is what would go down.
2. **Export Firestore and the Realtime Database** and keep the copy outside
   this project.
3. **Choose a limit that ordinary growth will not reach.** Ten times today's
   use was estimated at about $4 a month with the website on Firebase.

## Turning it on

Create the service account and its permissions, before deploying: a deploy of
all functions fails while the account is missing.

```bash
P=shia-comapnion
SA=billing-cutoff@$P.iam.gserviceaccount.com
gcloud iam service-accounts create billing-cutoff --project $P
gcloud iam roles create billingCutoff --project $P \
  --title "Billing cut-off" \
  --permissions resourcemanager.projects.deleteBillingAssignment
for role in projects/$P/roles/billingCutoff roles/run.invoker \
    roles/eventarc.eventReceiver; do
  gcloud projects add-iam-policy-binding $P \
    --member "serviceAccount:$SA" --role "$role" --condition None
done
firebase deploy --only functions:cutOffBilling --project $P
```

If Google refuses the one-permission role, use `roles/billing.projectManager` on
the project instead (it can also link billing).

Try it with a cost under the budget. The log should say `Billing: 0.01 of 1
this month`:

```bash
gcloud pubsub topics publish billing-budget --project $P \
  --message '{"costAmount": 0.01, "budgetAmount": 1}'
```

**Never publish a cost at or over the budget to try it: that is the real
thing.** Then, in the console's Budgets & alerts, open the budget that covers
this project alone and connect it to the topic `billing-budget`.

## After it fires

Find out what the cost was. Raise the budget or disconnect it from the topic,
**then** link billing again (Billing > Account management): while the month's
cost is over the budget, the next notice cuts it off again. Deploy the
functions again if they do not come back by themselves.

**To turn it off:** disconnect the budget from the topic.
