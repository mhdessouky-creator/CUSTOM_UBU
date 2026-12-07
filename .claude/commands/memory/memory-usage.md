# memory-usage

Manage persistent memory storage.

## Usage
```bash
ruflo memory store --key <key> --value <data> [--namespace <namespace>]
ruflo memory retrieve --key <key> [--namespace <namespace>]
ruflo memory list [--namespace <namespace>] [--limit <n>]
ruflo memory delete --key <key> [--namespace <namespace>] [--force]
ruflo memory purge --namespace <namespace> [--dry-run] [--force]
```

`memory purge` permanently deletes every entry in a namespace.

## Options
- `--key <key>` - Memory key for store, retrieve, or delete
- `--value <data>` - Data to store
- `--namespace <namespace>` - Memory namespace
- `--limit <n>` - Maximum entries to list
- `--force` - Delete without confirmation
- `--dry-run` - Report how many entries a purge would permanently delete without deleting them

## Examples
```bash
# Store memory
ruflo memory store --key "project-config" --value '{"api": "v2"}'

# Retrieve memory
ruflo memory retrieve --key "project-config"

# List entries
ruflo memory list --limit 20

# Delete one key
ruflo memory delete --key "project-config" --force

# Preview permanently deleting every entry in a namespace
ruflo memory purge --namespace "stale-cache" --dry-run
```
