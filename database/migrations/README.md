# Database migrations

Migrations are forward-only and executed in lexical order by SQLx after checksum verification. Do not edit a migration after any public release; add a new migration.

Runtime opens SQLite with foreign keys enabled, WAL, busy timeout, trusted schema off where supported, and restrictive file permissions. Sensitive `*_enc` fields contain versioned AEAD envelopes whose key is held by the OS key store. Migration tests must cover empty/current/old/large/corrupt/no-space databases and interrupted backfills.
