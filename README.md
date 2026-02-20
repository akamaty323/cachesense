# CacheSense

[![CI](https://github.com/akamaty323/cachesense/actions/workflows/ci.yml/badge.svg)](https://github.com/akamaty323/cachesense/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Transparent macOS Cache Cleaner**

A lightweight, open-source utility to reclaim disk space by cleaning development and application caches on macOS.

## Features

- **Developer-focused**: Xcode, npm, pnpm, Yarn, Homebrew, CocoaPods, Gradle, Cargo, Go
- **Safety levels**: SAFE, MODERATE, CAUTION - you control what gets deleted
- **Transparent**: Full visibility into what will be cleaned before deletion
- **Lightweight**: Single shell script, no dependencies, <1MB
- **Privacy-first**: No telemetry, no network access

## Quick Start

```bash
# One-line install
curl -fsSL https://raw.githubusercontent.com/akamaty323/cachesense/main/install.sh | bash

# Or clone and run
git clone https://github.com/akamaty323/cachesense.git
cd cachesense
./scripts/cachesense.sh scan
```

## Installation

### One-Line Install (Recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/akamaty323/cachesense/main/install.sh | bash
```

### Homebrew

```bash
brew tap akamaty323/cachesense
brew install cachesense
```

### Swift CLI (from source)

```bash
git clone https://github.com/akamaty323/cachesense.git
cd cachesense
swift build -c release
cp .build/release/cachesense /usr/local/bin/
```

### Manual

```bash
curl -fsSL https://raw.githubusercontent.com/akamaty323/cachesense/main/scripts/cachesense.sh \
  -o /usr/local/bin/cachesense
chmod +x /usr/local/bin/cachesense
```

## Usage

```
cachesense scan [--dev]           Scan caches and show sizes
cachesense clean [OPTIONS]        Clean caches
cachesense list                   List all cache targets
cachesense version                Show version

Clean Options:
  --safe       Only clean SAFE level caches (default)
  --deep       Clean SAFE + MODERATE caches
  --dev        Only developer-related caches
  --dry        Dry run - show what would be deleted
  --yes, -y    Skip confirmation prompt
```

## Examples

```bash
# Scan all caches
cachesense scan

# Scan only developer caches
cachesense scan --dev

# Preview what would be cleaned
cachesense clean --safe --dry

# Clean SAFE caches with confirmation
cachesense clean --safe

# Clean SAFE + MODERATE without confirmation
cachesense clean --deep -y

# Clean only developer caches
cachesense clean --safe --dev
```

## Safety Levels

| Level | Description | Auto-clean |
|-------|-------------|------------|
| **SAFE** | Always safe to delete, regenerated automatically | Yes |
| **MODERATE** | Safe, but may require app restart | With confirmation |
| **CAUTION** | May affect functionality, use with care | Manual only |

## Supported Caches

### SAFE (Always Safe)
- Xcode DerivedData & Archives
- npm, pnpm, Yarn caches
- Homebrew download cache
- CocoaPods cache
- Gradle, pip, Cargo, Go build caches
- Adobe cache
- Electron update caches

### MODERATE (App Restart May Be Required)
- VS Code cache
- Browser caches (Chrome, Safari, Firefox)
- Spotify, Slack, Discord caches
- Application logs

### CAUTION (Use With Care)
- iOS Simulator cache
- iCloud sync cache

## Typical Space Savings

| User Type | Expected Savings |
|-----------|-----------------|
| iOS Developer | 10-30 GB |
| Web Developer | 5-15 GB |
| General User | 2-5 GB |

## Roadmap

- [x] Phase 1: Shell Script MVP
- [x] Phase 2: Swift CLI (faster scanning, better safety)
- [ ] Phase 3: SwiftUI MenuBar App

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Comparison

| Feature | CacheSense | CleanMyMac | OnyX |
|---------|------------|------------|------|
| Price | Free | $89.95/yr | Free |
| Open Source | Yes | No | No |
| Developer Focus | Yes | Limited | No |
| Transparency | Full | Black box | Partial |
| Memory Usage | <10MB | ~500MB | ~100MB |
