# Ingestion — WS06, WS08

Source-specific ingestion configuration, schema contracts and landing
conventions. Orchestration itself lives in [../data-factory/](../data-factory/).

| Path | Source | Requirements |
|---|---|---|
| [erp/](erp/) | The ERP operational database | ING-002 |
| [blob-storage/](blob-storage/) | Azure Blob Storage sources and the landing zone | ING-008 |
| [documents/](documents/) | Documents, runbooks, operational descriptions | ING-007 |

## ⚠ Amazon S3 has no directory (ING-006)

PLAN.md section 11.2 requires ingestion from **Amazon S3**, and it is a `MUST`
in [../../docs/prd/requirements.md](../../docs/prd/requirements.md).
`blob-storage/` is Azure Blob Storage, which is not the same thing.

Either add `s3/` here or confirm S3 has moved out of scope. This is the one
PRD `MUST` the current structure does not cover.

Whichever way it goes, the S3-specific points still need recording somewhere:

- **Credentials.** S3 has no Managed Identity equivalent. Keys in Key Vault
  with a rotation schedule (SEC-005); IAM policy granting read on named
  prefixes and nothing else.
- **Egress cost.** Data leaving S3 is billed by AWS. It counts against NFR-004
  and is easy to miss because it never appears on the Azure bill.
- **Schema contract.** Record expected object naming, format and schema. An
  upstream format change should fail a validation check, not load silently
  corrupted data.

## ERP extraction (ING-002)

Incremental, via watermark or change tracking — the mechanism is part of OD10.
Extraction reads the ERP database; nothing else in the platform does.

## Documents (ING-007)

Runbooks, operational descriptions and approved file sources land in storage
and are then processed by
[../../ai-engineering/document-processing/](../../ai-engineering/document-processing/).

Division of responsibility: this directory gets the file into the landing zone
with its metadata intact; the AI platform extracts, chunks, embeds and indexes
it.

**Metadata captured at landing time is what makes document-level access
control possible later (AI-006).** Source, owner, classification, effective
date and retention must be recorded when the document arrives. Reconstructing
them afterwards is unreliable, and a RAG system that cannot tell who may see a
chunk cannot enforce AI-008.

## Landing zone conventions

Immutable raw landing, partitioned by source and date:

    <source>/<yyyy>/<mm>/<dd>/<object>

**Raw files are never modified in place.** Reprocessing reads the raw copy
again — which it will, because chunking and embedding strategies get tuned,
and a change to them should not require re-fetching from the source.
