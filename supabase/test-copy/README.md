# Test copy of eDak

`test.html` signs in as one of 20 made-up people. They live in a separate Supabase project, "eDak test copy"
(`foefbgvfaztoscqvilhf`), with its own file storage. It sends no emails. `config.js` switches one browser tab to it.

- `schema.sql`: the database as it was on 1 January 2027, without data and without the mail and backup timers.
- `test-accounts.sql`: the made-up people and schools, their accounts, and "Start afresh".
- `functions/`: file upload and view for the test copy. `ai-letter` is the same file as in the real one.

After a migration on the real database, run the same migration on the test copy too.
To end the test: delete the Supabase project, `test.html`, `test.js`, `test.css`, this folder, and the second part of `config.js`.
