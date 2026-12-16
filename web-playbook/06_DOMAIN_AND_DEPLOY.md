# 06 — Publishing and domain

## Accounts and ownership

- The repository lives in the **client's GitHub account** (or a GitHub organization in their name). JNPR Labs is added as a collaborator.
- GitHub Pages is **free for public repositories**, so client repositories are **always public**. Never use a paid GitHub plan. Website code and content are public by nature anyway. Never commit secrets.
- The domain stays with the client's registrar (GoDaddy, Namecheap, Cloudflare…).

## Publish with GitHub Pages

1. Push the starter repo to the client's GitHub.
2. Repository → **Settings → Pages → Source: GitHub Actions**.
3. The workflow in `.github/workflows/` builds `/dist` and deploys it on every push to `main`.
4. The site is first available at `https://<user>.github.io/<repo>/` for review.

## Connect a custom domain

In the repository: **Settings → Pages → Custom domain** → enter `www.clientdomain.com` (or the apex domain). Then, at the registrar's DNS:

| Type | Name | Value |
|---|---|---|
| A | `@` | `185.199.108.153` |
| A | `@` | `185.199.109.153` |
| A | `@` | `185.199.110.153` |
| A | `@` | `185.199.111.153` |
| CNAME | `www` | `<user>.github.io` |

Optionally, add the AAAA (IPv6) records listed in GitHub's documentation.

Then:
- Wait for DNS to propagate (minutes to a few hours).
- Tick **Enforce HTTPS** once the certificate is issued.
- **Verify the domain** in the GitHub account settings, to prevent domain takeover.

Always double-check these values against GitHub's current documentation ("Managing a custom domain for your GitHub Pages site") before a launch.

## Launch checklist

- [ ] Domain resolves with and without `www`, and HTTPS works.
- [ ] Old URLs redirect to the new ones.
- [ ] `sitemap.xml`, `robots.txt`, favicon and Open Graph image are correct.
- [ ] Forms send to the right address.
- [ ] Analytics or cookie notice in place, if the client uses them.
- [ ] The admin login works for the client.
- [ ] A publish from the admin reaches the live site.
