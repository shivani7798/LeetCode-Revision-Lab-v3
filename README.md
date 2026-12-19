# LeetCode Revision Lab

A static, multi-user LeetCode practice tracker. GitHub Pages hosts the frontend; Supabase provides email/password + Google authentication and persistent per-user progress.

## What's included

- Email/password sign-up and sign-in, plus Google OAuth.
- Real problem metadata via the community-maintained [Alfa LeetCode API](https://github.com/alfaarghya/alfa-leetcode-api): problem title, slug, frontend ID, difficulty and topic tags when provided by the API.
- Search/filter catalogue, pagination, and direct links to LeetCode.
- Personal progress: status, confidence, time, attempts, hints, complexity explanation and notes.
- Spaced revision: successful recalls advance through 1, 3, 7 and 14-day intervals; a struggle schedules a next-day retry.
- Topic and difficulty analytics.
- User-specific weekly schedule.
- Supabase Row Level Security (RLS) policies.

## 1. Create the Supabase project

1. Create a project at https://supabase.com/.
2. Open **SQL Editor**, create a query, paste `supabase/schema.sql`, and run it.
3. Open **Project Settings → API**. Copy the Project URL and publishable key (or legacy anon key).
4. Copy `config.example.js` to `config.js` and fill in those two values.
5. Do not use the `service_role` key or any secret key in browser code. The publishable/anon key is intended for client use when RLS is correctly configured.

## 2. Configure authentication

In Supabase **Authentication → URL Configuration**:
- Set the Site URL to your GitHub Pages URL, e.g. `https://YOUR_GITHUB_NAME.github.io/leetcode-revision-lab/`.
- Add that exact URL to the Redirect URLs allow-list. Also add `http://localhost:5500/` for local testing if needed.

### Email/password
Email/password auth is enabled by default. If email confirmation is enabled, users must confirm their email before they can sign in. Configure SMTP for production email delivery if needed.

### Google sign-in
1. In Google Cloud Console, create an OAuth 2.0 Client ID of type **Web application**.
2. Add the Supabase callback URL shown in Supabase **Authentication → Providers → Google** to Google's **Authorised redirect URIs**. It looks like `https://YOUR_PROJECT_REF.supabase.co/auth/v1/callback`.
3. Copy the Google Client ID and Client Secret into Supabase's Google provider settings and enable the provider.
4. Keep the Google Client Secret in Supabase only; never put it in this repository.
5. Confirm the GitHub Pages site URL is in Supabase's redirect allow-list.

## 3. Run locally

This is a browser ES-module app, so use a local web server (not `file://`).

```bash
cp config.example.js config.js
# edit config.js with your Supabase URL and publishable/anon key
python3 -m http.server 5500
```

Open http://localhost:5500. Test email sign-up, email sign-in, Google sign-in, adding a problem and checking that it persists after refresh.

## 4. Deploy to GitHub Pages

1. Create a GitHub repository, e.g. `leetcode-revision-lab`.
2. Upload the project files to the repository root, including `.github/workflows/deploy.yml`.
3. Add your configured `config.js` to the repository root. It contains only the Supabase URL and public publishable/anon key. Never commit service-role keys or OAuth client secrets.
4. In repository **Settings → Pages**, set **Build and deployment → Source** to **GitHub Actions**.
5. Push to `main`. The included workflow deploys the static site.
6. Wait for the workflow to complete. The site URL will be shown in the Pages settings.
7. Add that deployed URL to Supabase Authentication → URL Configuration → Redirect URLs.

GitHub Pages sites are public. The app code and Supabase publishable key are visible to visitors; data privacy is enforced by Supabase RLS, not by hiding frontend code.

## Problem catalogue integration and limitations

The app calls `https://alfa-leetcode-api.onrender.com/problems?limit=100&skip=...` and maps the community API response into the app's catalogue. The upstream project documents `/problems`, `limit`, `skip`, `tags` and `difficulty` query parameters. This is not an official LeetCode API and the hosted community endpoint may sleep, rate-limit, change response shape, or become unavailable. The app reports catalogue failures without deleting or affecting saved progress.

The app does not scrape LeetCode pages, request LeetCode credentials/cookies, or automatically sync a user's private LeetCode submission history. Users add problems to their tracker themselves.

## Revision model

A tracked problem can be reviewed from the Revision Queue. Successful recalls advance through intervals of 1, 3, 7 and 14 days. After the fourth successful review it is marked Mastered. A struggled review resets the sequence and schedules tomorrow. The first successful recall after a struggle restarts at the 1-day interval.

## Security notes

- Supabase RLS is enabled on both user tables. Policies use `auth.uid() = user_id`.
- Frontend contains only the Supabase project URL and publishable/anon key.
- Never expose a Supabase service_role key, database password, Google OAuth secret, or LeetCode session cookie.
- Review RLS policies before adding new tables or exposing any additional data.
- If you fork this project, configure your own Supabase and OAuth credentials.

## Source references

- Alfa LeetCode API documentation: https://github.com/alfaarghya/alfa-leetcode-api
- Supabase JS password auth: https://supabase.com/docs/reference/javascript/auth-signinwithpassword
- Supabase JS OAuth: https://supabase.com/docs/reference/javascript/auth-signinwithoauth
- Supabase Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- GitHub Pages with Actions: https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages
