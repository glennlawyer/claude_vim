# Project Instructions for Claude

# Critical Rules

1. **Never delete files without confirmation**
2. **Always ask before modifying `install.sh`**
2. **Check existing patterns before adding new ones**
3. **Write ADRs before implementing significant architecture changes**
4. **Update documentation progressively, not at the end**
5. **Commit frequently with meaningful messages**


# Use `uv` for managing all python dependencies and commands

# Use the `src` folder for all code involving the project

divide code into modules

<good-example>
```
{project}/
├── src/
│   ├── __init__.py
│   ├── main.py 
│   ├── cli/
│   │   ├── __init__.py
│   │   └── commands/
│   │       ├── account.py       # Account management commands
│   ├── db/
│   │   ├── __init__.py
│   │   ├── connection.py        # DuckDB connection management
│   │   ├── schema.sql           # Full schema definition
│   │   └── migrations/          # Schema migrations (if needed)
│   ├── models/
│   │   ├── __init__.py
│   │   ├── account.py           # Account, ...
│   ...
│   ...
```
</good-example>

# Coding standards

## SQL

### write queries as strings, then execute

when setting up and running sql queries, first create the query as a string then pass that string into the db engine.
<good example>
conn = duckdb.connect('badgerpile.db')
list_accounts_q=f"""
SELECT *
FROM Accounts
"""
conn.execute(table_q).fetchall()
</good example>
<good example>
table_q="SELECT table_name FROM information_schema.tables WHERE table_schema='main' ORDER BY table_name"
conn.execute(table_q).fetchall()
</good example>
<bad example>
conn.execute("SELECT table_name FROM information_schema.tables WHERE table_schema='main' ORDER BY table_name").fetchall()
</bad example>

# Use the `docs` folder for saving and managing context

Documentation is memory - what you write survives across sessions. The `docs` folder is where this memory is stored. Reading and writing to the `docs` folder happens through a structured workflow managed by slash commands defined in .claude/


- Session files are short-term memory (current work state)
- Work summaries are long-term memory (completed work documentation)
- ADRs capture the "why" behind decisions
- Implementation plans track progress through phases

## docs folder structure
```
docs/
├── sessions/                    # Session summaries (short-term memory)
│   └── session-YYYYMMDD-*.md
├── architecture/
│   └── adrs/                   # Architecture Decision Records
│       └── adr-NNN-*.md
└── work/{branch}/              # Feature work (long-term memory)
    ├── README.md               # Feature overview
    ├── implementation-plan.md  # Progress tracking
    └── context/                # Detailed work summaries
        └── YYYY-MM-DD-*.md
```

Git branch names match documentation folders:
- Branch `feature-auth` → `docs/work/feature-auth/`
- Branch `bugfix-login` → `docs/work/bugfix-login/`

## Usage rules

### Planning/pre-work

- Create ADRs before implementing significant decisions

### Starting work

1. Run `/new-session` or `/new-feature <name>`
2. Read the context it provides
3. Begin implementation

### During Work
- Update session file with progress
- Run `/update-plan` to track progress

### Completing Work
1. Run `/work-summary` to document what was done
2. Run `/end-session`
3. Commit with descriptive message


## Slash Commands

| Command | Purpose |
|---------|---------|
| `/new-session` | Start a work session with context loading |
| `/end-session` | End session, update status, offer to commit |
| `/resume-session` | Resume with minimal context |
| `/work-summary <topic>` | Create detailed work summary |
| `/new-adr <title>` | Create Architecture Decision Record |
| `/new-feature <name>` | Create feature branch and structure |
| `/update-plan` | Update implementation plan progress |

### Context Management

Check `/context` regularly during work sessions:
- **Above 50%**: Continue normally
- **25-50%**: Consider creating a work summary
- **Below 25%**: Stop, save work, restart fresh

When context is low:
1. Run `/work-summary` to document progress
2. Run `/end-session` to wrap up
3. Commit and push
4. Restart Claude Code
5. Run `/resume-session`


# Testing

Run tests before committing:
```bash
# Add your project's test commands here
npm test
# or
pytest
# or
go test ./...
```

