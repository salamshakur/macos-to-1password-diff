# Password Diff Helper

Compare your macOS Passwords export (old) against your 1Password export (new) to find entries that exist in the old list but are missing from the new list.

## What it does
- Parses both CSVs and normalizes the URL to a domain token.
- Compares using a composite key: domain + username, so multiple accounts per site are preserved.
- Outputs all missing entries (from old but not in new) into `missing_from_new.csv` with the original macOS columns.
- Prints a concise summary of missing `(domain | username)` pairs.

## Inputs
Place these files in the same folder as the script:
- `old_passwords.csv`: Exported from macOS Passwords (built‑in Passwords app)
  - Expected headers include: `Title, URL, Username, Password, Notes, OTPAuth`
- `new_passwords.csv`: Exported from 1Password
  - Expected headers include: `Title, Url, Username, Password, OTPAuth, ...`

Note the slight header difference: macOS uses `URL`, 1Password uses `Url`.

## How domain matching works
The script extracts a simplified domain token from each URL. For example, `https://www.example.com/login` becomes `example`. This normalization is resilient to malformed URLs.

If you prefer matching on the registered domain (e.g., `example.co.uk` instead of only `example`), see the configuration section below.

## How comparison works
By default, the script compares on:
- Domain token (derived from URL)
- Username (case-insensitive)

This ensures multiple accounts on the same site are preserved and compared correctly.

## Usage
From the `passwords` directory:

```bash
ruby filter.rb
```

The script will:
- Print the number of missing account pairs
- Print each missing pair as `domain | username`
- Write the full rows from the old CSV to `missing_from_new.csv`

## Output
- `missing_from_new.csv` with columns in macOS order: `Title, URL, Username, Password, Notes, OTPAuth`

## Configuration tweaks
- Change comparison key:
  - If you want to differentiate multiple credentials for the same username, extend the key to include password.
  - In `filter.rb`, replace the `key = [domain, username]` line with:
    ```ruby
    password = (row['Password'] || '')
    key = [domain, username, password]
    ```
- Change domain extraction:
  - Current behavior returns the second-level label (e.g., `example` from `www.example.com`).
  - For public‑suffix aware registered domains (e.g., `example.co.uk`), consider using a gem like `public_suffix` and replace `main_domain` accordingly.

## Notes
- The script streams CSVs and uses Sets for O(1) lookups; it does not load entire files into memory.
- Column order in the output is fixed by writing values explicitly in the expected header order to avoid mismatches.

## Requirements
- Ruby (tested with the system Ruby on macOS)

## Troubleshooting
- If you see 0 results but expect some: check that usernames in the two exports match; the comparison is case-insensitive for usernames, but the services may export different usernames for the same site.
- If a CSV has different header names, update the header keys in `filter.rb` accordingly.