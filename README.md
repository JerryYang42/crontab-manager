# crontab-manager

A Git-based system for managing crontab jobs across multiple machines (macOS, EC2, etc.).
All jobs are defined in a single YAML file. A deploy script reads the config, filters jobs
by host, and installs the crontab. Every change is tracked via Git commits — fully traceable
and auditable.

---

## Features

- **Single source of truth** — all jobs defined in `crons.yaml`
- **Per-host targeting** — assign jobs to `macos`, `ec2`, or any named host
- **Enable/disable toggle** — flip a job on/off without deleting it
- **Full audit trail** — Git history tracks every change, who made it, and why
- **Deploy log** — every deployment recorded with timestamp, host, and git SHA
- **Optional CI/CD** — auto-deploy to EC2 on push via GitHub Actions

---

## Repo Structure

```
crontab-manager/
├── README.md
├── crons.yaml                  # Source of truth — all jobs + machine assignments
├── deploy.sh                   # Reads crons.yaml, installs crontab for current host
├── scripts/                    # Scripts that cron jobs invoke
│   ├── backup.sh
│   ├── cleanup.sh
│   └── health_check.py
├── logs/
│   └── .gitkeep                # Deploy log written here (gitignored)
├── .env.example                # Template for secrets / env vars
├── .gitignore
└── .github/
    └── workflows/
        └── deploy.yml          # (Optional) Auto-deploy to EC2 on push
```

---

## Quick Start

### 1. Clone the repo on each machine

```bash
git clone git@github.com:yourname/crontab-manager.git ~/crontab-manager
cd ~/crontab-manager
```

### 2. Install the only dependency

```bash
pip install pyyaml --break-system-packages
# or: pip3 install pyyaml
```

### 3. Configure your host type (first time only)

By default, `deploy.sh` detects `macos` via `uname` and falls back to `ec2`.
You can override this with an environment variable:

```bash
export CRON_HOST=ec2       # Force a specific host label
```

Or persist it in your shell profile (`~/.zshrc`, `~/.bashrc`):

```bash
echo 'export CRON_HOST=ec2' >> ~/.bashrc
```

### 4. Copy and fill in secrets

```bash
cp .env.example .env
# Edit .env with your actual values — this file is gitignored
```

### 5. Deploy

```bash
chmod +x deploy.sh
./deploy.sh
```

### 6. Verify

```bash
crontab -l
```

---

## Adding or Changing a Job

1. Edit `crons.yaml`
2. Test with dry-run: `./deploy.sh --dry-run`
3. Deploy: `./deploy.sh`
4. Commit: `git add crons.yaml && git commit -m "feat: describe your change"`
5. Push: `git push`

---

## `crons.yaml` Reference

```yaml
jobs:
  - name: my-job               # Unique identifier (used in comments in crontab)
    schedule: "0 2 * * *"      # Standard cron expression
    command: ~/crontab-manager/scripts/backup.sh
    hosts: [ec2]               # List of hosts this job runs on
    enabled: true              # Set false to disable without deleting
    description: "Nightly backup to S3"   # Optional, for documentation
```

### Host Labels

| Label    | When used                                |
|----------|------------------------------------------|
| `macos`  | Auto-detected when `uname` returns Darwin |
| `ec2`    | Default fallback on Linux                |
| custom   | Set `CRON_HOST=myhost` env var           |

---

## Auditing

Every deploy is a Git commit. To review history:

```bash
git log --oneline crons.yaml          # See all changes to job config
git diff HEAD~1 crons.yaml            # What changed in the last commit
git show abc1234                      # Full detail of a specific commit
```

Deploy log (written to `logs/deploy.log`, gitignored):

```
2024-11-01T02:00:01Z | ec2      | abc1234 | 3 jobs installed
2024-11-02T09:15:44Z | macos    | def5678 | 2 jobs installed
```

---

## Auto-Deploy via GitHub Actions (Optional)

Add your EC2 details as GitHub Secrets:

| Secret           | Value                        |
|------------------|------------------------------|
| `EC2_HOST`       | Your EC2 public IP or domain |
| `EC2_USER`       | e.g. `ec2-user` or `ubuntu`  |
| `EC2_SSH_KEY`    | Contents of your private key |

Then enable `.github/workflows/deploy.yml`. Every push to `main` will SSH into
your EC2 instance, pull the latest changes, and run `deploy.sh`.

---

## Requirements

| Tool       | macOS         | EC2 (Amazon Linux / Ubuntu) |
|------------|---------------|-----------------------------|
| `bash`     | Built-in      | Built-in                    |
| `python3`  | Built-in      | `sudo yum/apt install python3` |
| `pyyaml`   | `pip install pyyaml` | `pip install pyyaml`  |
| `git`      | Built-in (Xcode CLT) | `sudo yum/apt install git` |

---

## Security Notes

- **Never commit secrets.** Use `.env` (gitignored) and reference env vars in your scripts.
- **Restrict `.env` permissions:** `chmod 600 .env`
- **Use full paths** in `command` fields — cron runs with a minimal `PATH`.
- Rotate SSH keys and review deploy log regularly for unexpected runs.
