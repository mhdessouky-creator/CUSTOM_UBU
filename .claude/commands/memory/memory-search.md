# memory-search

Search through stored memory.

## Usage
```bash
ruflo memory search --query <text> [options]
```

## Options
- `--query <text>` - Search query
- `--type <type>` - Search type (semantic, keyword, hybrid)
- `--limit <n>` - Result limit

## Examples
```bash
# Search memory
ruflo memory search --query "authentication"

# Keyword search
ruflo memory search --query "api" --type keyword

# Limited results
ruflo memory search --query "config" --limit 10
```
