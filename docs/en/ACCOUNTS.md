# Router accounts

## Roles

| Account | Purpose |
| --- | --- |
| Owner admin | permanent administration |
| Maintenance account | temporary, for assisted maintenance |

## Why it needs attention

- A password that has been typed into a chat, ticket or document should be treated as exposed.
- An IP allowlist does not replace a password: anyone who controls an allowed host (or a LAN host behind it)
  can try to log in. Use a long, unrelated password per account.
- RouterOS scripts and schedulers have an **owner**. In this setup the MPTM scripts belong to the
  maintenance account. Removing or disabling an owner may stop them (not tested here).

## Options, safest first

1. **Change the password** of the maintenance account. Nothing else changes.
   `/user set <maintenance> password="<new long password>"`
2. **Limit where it may log in from:** `/user set <maintenance> address=<admin IP>/32,<LAN>/24`
3. **Retire it:** log in as the owner admin, export, run
   [take-ownership.rsc](../../deployment/take-ownership.rsc), check the owners it prints,
   `/user disable <maintenance>`, then confirm within 10 minutes that the guard run count still rises and
   `/system script run MPTM-DB-Publisher` succeeds. Remove the account only after that.
   Roll back with `/user enable <maintenance>`.

Keep at least one other working admin account before disabling any.

> **take-ownership.rsc is untested.** Only its syntax was checked; it has never been run on a router, and the owner chose to leave it that way. It removes and re-creates scripts (including the token script) and schedulers. Export first, run it only with another working admin account, and verify every script afterwards.
