# Hosted POS data setup

This POS uses Supabase's free tier for cloud persistence. Orders and inventory are stored in Supabase; the browser keeps a local cache for offline/local-only use.

## Configure Supabase

1. Create a project at [supabase.com](https://supabase.com/) and wait for its database to finish provisioning.
2. In the Supabase dashboard, open **SQL Editor**, paste the contents of `supabase_setup.sql`, and run it. Re-run this script when updating an existing POS database; it adds date-specific inventory and the permission needed to clear a selected day's orders. Existing undated inventory balances are assigned to the date this migration runs.
3. In **Authentication > Users**, create a user for each staff member. Keep public sign-ups disabled; only accounts you create should be able to sign in.
4. Open `pos_menu.html` and replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_KEY` with the Project URL and anon/public key from **Project Settings > API**. These values are intended for browser use; the database's row-level security policies protect the data.
5. Host `pos_menu.html` on any static host that serves HTTPS, then sign in with a staff account. Use the same Supabase project and URL for every hosted device that should share the data.

The first successful sign-in imports any existing `bonafide_new_pos` browser data if the cloud tables are empty. Once cloud rows exist, cloud data becomes the source of truth. **Use this device only** stays local and does not sync. Use the report date selector to review that day's orders, sales, and inventory. Clearing a selected day permanently deletes its orders after confirmation.

Do not remove the row-level security policies or put a `service_role` secret in this HTML file. The app saves orders and inventory through authenticated requests; a failed cloud save is shown in the POS header while the browser cache is retained.
