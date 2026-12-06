# Local memory acceptance tests

- Memory is off by default; list returns empty.
- Adding while memory is off fails.
- Enabling memory allows adding up to 50 notes, each at most 500 characters.
- A note can be edited and deleted by ID.
- Disabling memory deletes all saved notes.
- Clear deletes every note.
- No network permission or remote sync is introduced by the memory store.
- UI must disclose that notes remain in app-private storage and are not encrypted against a compromised/rooted device; users must not save passwords, payment details, or secrets.
