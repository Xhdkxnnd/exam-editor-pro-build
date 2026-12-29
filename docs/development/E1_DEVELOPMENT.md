function content(value) {
    const iterate =
      typeof value === "string" ? undefined : value?.[iteratorKey];
    if (typeof iterate !== "function") {
      return emitBlock(value);
    }

    // Reuse the method from a potentially stateful getter, with its original
    // receiver. The for-of loop closes the iterator if the host rejects a block.
    const blocks = { [iteratorKey]: () => apply(iterate, value, []) };
    for (const block of blocks) {
      emitBlock(block);
    }
  }

### 20.14 Restore modes, identity collisions, embedded-project import, and stale-editor conflicts

**Review date:** 2026-12-29. **Evidence baseline:** Run 1967 commit `217a9cb4169d6d64522e8ecfdbcd16417408a039`; source-only review. This section resolves the restore/conflict policy left open in §20.13. It is a proposed contract, not implementation authorization.

#### 1967 behavior confirmed from source

| Route | Observed behavior | Consequence |
|---|---|---|
| Backup export | `BackupService.exportBackup()` calls `ExamDatabase.all()` and serializes every returned document, including referenced image/background/logo bytes. The outer envelope is `professional_exam_editor_backup`, version 1. | The exported backup represents the full document collection returned by the database, not a selected subset. |
| Backup import | `BackupService.importBackup()` iterates the backup documents and calls `ExamDatabase.save(ExamDocument.fromMap(map))` for each one. It does not compare IDs/content or ask for a conflict policy. | Import is incremental and non-atomic; matching IDs are silently replaced because `ExamDatabase.save()` uses SQLite `ConflictAlgorithm.replace`. Documents absent from the backup remain untouched. |
| Persistence identity | `exams.id` is the primary key. `save()` replaces a row with the same ID and updates the cache. There is no revision column or expected-revision check. | The current database has identity-based last-write-wins behavior, not conflict detection. |
| Normal new exam creation | The home flow explicitly offers independent creation or overwrite of a matching grade/subject/type record. Overwrite requires a second confirmation and reuses the previous ID and creation date. | This is an explicit product-level overwrite choice; it must not be confused with an import collision rule. |
| Embedded PDF project import | The PDF import flow starts with a newly generated temporary document ID. `_restoreEmbeddedProject()` restores the embedded content/assets, then the caller installs its pages and metadata into the current editor state and saves through that current document identity. The embedded project's original document ID is not adopted. | The current user-facing PDF import flow behaves as creation of a new local document, not replacement of the source document or an existing record with the embedded ID. |
| Generic third-party PDF import | Imported pages are added to the current import editor, whose identity was generated for that import flow. | It also behaves as creation of a new local document. |
| Concurrent/stale editor saves | The editor saves a full document through `ExamDatabase.save()`; neither the editor nor database carries a revision token or checks whether the persisted document changed since the editor opened. | A stale editor can silently replace a newer full-document state. |

**Evidence limits:** this review inspected the pinned source only. It did not inspect a live database, actual backup files, or real user documents, and did not run tests. The code's current behavior is evidence, not a recommendation to preserve that behavior.

#### Recommended restore semantics

Use two explicitly named restore modes. **Merge is the safe default; replace-all is an explicit destructive operation.**

1. **Merge restore (default):** preserve documents already on the device; add backup documents whose IDs do not exist locally. For a matching ID:
   - If the existing and incoming canonical document states are equivalent, treat the incoming record as an idempotent no-op.
   - If they differ, raise an identity collision. Do not silently overwrite either version.
   - Offer explicit resolution: keep the local version; replace it with the backup version after a clear confirmation; or restore the backup version as a separate copy with a newly assigned document ID.
2. **Replace-all restore (explicit):** replace the complete local document collection with the complete validated backup set. Require a clearly worded confirmation that existing local documents not present in the backup will be removed. This mode is appropriate when the user intends an exact collection-level restore, such as restoring onto a device whose current collection should be discarded.
3. Both modes use the all-or-nothing batch protocol in §20.13. The selected mode and its outcome must be visible to the caller. No document or cache state is published as successfully restored until the database transaction commits and asset references are recoverable.
4. A backup that contains duplicate document IDs within itself is invalid for ordinary restore. Do not let iteration order decide which copy wins. Report the duplicate IDs and reject the batch unless a separately designed recovery flow explicitly resolves them.

**Identity-collision comparison:** do not compare raw serialized JSON alone. Restored asset paths are newly allocated and therefore differ even when the underlying asset bytes are identical. Compare canonical document semantics and referenced asset content fingerprints, while excluding storage-location-only differences. The fingerprint contract must be versioned and deterministic. If equivalence cannot be established safely, classify the record as a conflict rather than guessing.

#### Embedded PDF project identity

The default PDF project import operation should continue to mean **import as a new document**, but the implementation contract must make that identity rule explicit:

- Allocate a fresh local document ID for the imported project; never adopt the embedded source ID as the local primary key.
- Preserve the embedded document's user-facing content and metadata (title, subject, grade, language, document type, page content, and sheet settings) subject to validation and the current import flow's explicit product constraints.
- Retain the source document ID as import provenance, not as the new local identity. If the source ID collides with a local ID, this must not cause replacement.
- If a future workflow offers “replace the currently open document with this embedded project,” make it a separate explicit action with confirmation and the same stale-revision guard as an ordinary editor save. It must not be inferred from matching embedded IDs.

This preserves the existing mental model of selecting a PDF to import as a new local item, while preventing an attachment from silently taking ownership of an unrelated local record.

#### Stale-editor and concurrent-write contract

Adopt optimistic concurrency at the Persistence boundary:

- Each committed document has a monotonically increasing local revision (or an equivalent opaque concurrency token) managed by Persistence, not by E1 or by user-editable document content.
- When an editor opens a document, it receives the committed revision it is editing. A save submits the document ID and expected revision.
- Persistence commits only if the stored revision still equals the expected revision; successful commit advances the revision atomically with the document write.
- If the revision differs, return a structured stale-revision conflict and leave the durable row and cache unchanged. Do not silently retry a full-document replacement using the newer revision.
- The application then offers an explicit resolution path: reload the latest version and discard local edits; compare/reconcile changes if a merge capability exists; or save the local work as a separate copy with a new ID. “Overwrite latest” may exist only as a deliberate, confirmed user action that rechecks the current revision at commit time.
- Autosave follows the same rule. It must never bypass conflict detection merely because the save was initiated in the background.
- Bulk restore and explicit replace operations must coordinate with open editors. A restore that changes/removes an open document invalidates its prior revision token, so the next stale editor save is rejected rather than resurrecting or overwriting old content.

A monotonically increasing revision must not be reset to an earlier value when restoring an older backup over an existing identity. For a replacement of an existing ID, Persistence advances the local revision from the current committed value. A newly imported copy starts a new local identity/revision lineage. Backup provenance may retain the source revision for diagnostics, but source revision is not authoritative for the destination database's concurrency token.

#### Architecture decision versus user-experience decision

| Concern | Architectural invariant | Product/UI choice |
|---|---|---|
| Backup restore | Explicit merge or replace-all mode; atomic batch; no silent ID collision overwrite | Which mode is preselected (recommend merge), confirmation wording, summary of added/skipped/conflicting/removed records |
| Same ID, different content | Never resolve by iteration order or last-write-wins; require a declared resolution | Keep local, replace from backup, or restore as a copy |
| Embedded PDF project | Fresh local identity by default; embedded source ID is provenance only | Whether to add a separate “replace current document” action later |
| Stale editor | Revision-checked conditional write; conflict leaves committed state/cache unchanged | Reload, compare/reconcile, save as copy, or explicitly confirmed overwrite |
| Restore while editor is open | Old editor token becomes stale; cannot silently resurrect replaced/deleted state | Notify user immediately or surface conflict on the next save |

#### Required acceptance tests before implementation is considered complete

- Merge adds documents with new IDs and preserves unrelated local records.
- Merge of the same backup twice is idempotent when canonical state and asset fingerprints match.
- Same ID with different content produces a conflict and never silently overwrites.
- Restore-as-copy allocates a new ID and retains source identity as provenance.
- Replace-all removes records absent from the backup only after explicit mode selection and successful batch commit.
- Duplicate IDs inside one backup reject the batch.
- Asset-path differences with identical asset bytes do not create false content conflicts.
- Embedded PDF import creates a fresh local ID even when its embedded ID matches an existing document.
- Explicit replace-current flow, if introduced, requires confirmation and expected-revision validation.
- Two editors opened at revision N: the first successful save advances to N+1; the second save using N is rejected without changing row/cache.
- Restore/replacement/deletion invalidates an open editor's prior revision token.
- Failed batch restore leaves the pre-restore document collection and published cache unchanged.

**Recommendation:** adopt merge as the default backup restore, with a separately confirmed replace-all mode. Treat differing content under the same ID as a conflict, not an overwrite. Treat embedded PDF project import as a new local document with a fresh ID. Add optimistic revision checks to every full-document save, including autosave. These rules preserve local work, make repeat imports predictable, and close the stale-editor data-loss path without conflating architectural guarantees with UI wording.

**Status:** source behavior — confirmed; restore modes, collision rules, PDF identity, and revision policy — recommended and recorded as proposed contract; no code or tests changed or run.
