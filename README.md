# launchprj – Bash Project Launcher

A lightweight Bash utility for managing, navigating, and preparing development projects directly from the terminal.

`launchprj` simplifies project access by allowing users to register project directories once and access them later using their registered names instead of repeatedly typing absolute paths.

When entering a project, it automatically detects and activates a supported Python virtual environment (if available), deactivates a previously active environment when switching projects, and checks the project's Git status.

---

## Features

- **Project registration:** Register projects using custom names and directory paths.
- **Project navigation:** Open registered projects using their names.
- **Direct path navigation:** Open projects using directory paths without registering them.
- **Registry management:** List, remove, and clear registered projects.
- **Automatic virtual environment detection:** Supports standard Python `venv`, `uv`, and Pipenv projects.
- **Virtual environment activation:** Automatically activates the detected Python virtual environment.
- **Environment switching:** Deactivates a previously active virtual environment before activating the environment belonging to the newly opened project.
- **Custom uv environment paths:** Supports custom environment locations configured through `UV_PROJECT_ENVIRONMENT`.
- **Git integration:** Checks Git status when entering a project.
- **Input validation:** Handles duplicate project names, invalid paths, missing arguments, and invalid options.
- **Persistent registry:** Stores registered projects in a configuration file.

---

## Requirements

- Bash shell
- Linux, Termux, or another compatible Unix-like environment
- Git (optional, required only for Git status checking)
- Python virtual environments (optional)
- Pipenv (optional, required only for Pipenv project detection and environment lookup)

---

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/JohnMawe/project_launcher_bash
```

### 2. Source the function

`launchprj` is implemented as a Bash function rather than a standalone executable.

It must be loaded into the current shell to allow it to change your working directory and activate virtual environments.

Add the following line to your `~/.bashrc`:

```bash
source /path/to/project_launcher_bash/launchprj.sh
```

> **Note:** Replace the path with the actual location of the script.

### 3. Reload your shell configuration

```bash
source ~/.bashrc
```

You can now use `launchprj` directly from your terminal.

---

## Usage

```bash
launchprj [OPTIONS] [PROJECT]
```

### Available Commands

| Command                     | Description                             |
| --------------------------- | --------------------------------------- |
| `launchprj PROJECT`         | Open a registered project               |
| `launchprj -d PATH`         | Open a project using its directory path |
| `launchprj --add NAME PATH` | Register a new project                  |
| `launchprj --list`          | List all registered projects            |
| `launchprj --remove NAME`   | Remove a registered project             |
| `launchprj --clear`         | Clear the project registry              |
| `launchprj -h`              | Display help information                |

---

## Examples

### 1. Register a project

```bash
launchprj --add adviceAPI ~/projects/adviceAPI
```

### 2. Open a registered project

```bash
launchprj adviceAPI
```

### 3. Open a project using its directory path

```bash
launchprj -d ~/projects/adviceAPI
```

### 4. List registered projects

```bash
launchprj --list
```

Example output:

```text
Registered projects:

adviceAPI            /home/user/projects/adviceAPI
MotiveSynk           /home/user/projects/MotiveSynk

Total: 2
```

### 5. Remove a registered project

```bash
launchprj --remove adviceAPI
```

The function requests confirmation before removing the project from the registry.

### 6. Clear the project registry

```bash
launchprj --clear
```

This operation also requires confirmation.

---

## Project Registry

Registered projects are stored in:

```text
~/.config/launcherprj/projects.conf
```

Each entry follows this format:

```text
PROJECT_NAME|ABSOLUTE_PROJECT_PATH
```

Example:

```text
adviceAPI|/home/user/projects/adviceAPI
MotiveSynk|/home/user/projects/MotiveSynk
```

The registry directory and file are automatically created when they do not exist.

### Registration Rules

When registering a project:

- The specified directory must exist.
- Relative paths are converted into absolute paths.
- Project names must be unique.
- Project names and paths cannot contain the `|` separator.

---

## Python Virtual Environment Management

When a project is opened, `launchprj` automatically detects and activates its Python virtual environment.

The function supports three environment management approaches.

### 1. Standard Python virtual environments

The function searches for the following directories, in order:

1. `.venv`
2. `venv`
3. `env`

For each directory, it checks whether the following activation script exists:

```text
bin/activate
```

### 2. uv projects

The function identifies a uv project when both of the following files exist:

```text
uv.lock
pyproject.toml
```

It then checks the configured environment location.

By default, uv uses:

```text
.venv
```

However, if `UV_PROJECT_ENVIRONMENT` is configured, the function uses that location instead.

If the environment does not exist, it displays a message recommending:

```bash
uv sync
```

### 3. Pipenv projects

The function identifies Pipenv projects by checking for:

```text
Pipfile
```

It then uses:

```bash
pipenv --venv
```

to retrieve the project's virtual environment path.

`PIPENV_IGNORE_VIRTUALENVS=1` is used to ensure Pipenv looks up the project's own environment rather than reusing an already active virtual environment.

If the environment does not exist, it recommends:

```bash
pipenv install
```

### Environment Detection Priority

When determining which environment to activate, the function follows this priority:

1. uv
2. Pipenv
3. Standard Python virtual environment

This means that if a project contains both uv and Pipenv configuration files, uv takes priority.

### Environment Switching

Before detecting the next project's environment, `launchprj` checks whether another Python virtual environment is already active.

If one is active, it deactivates it before proceeding.

This prevents a previously activated project's environment from remaining active when switching to another project.

### Example Project Structures

Standard venv:

```text
adviceAPI/
├── .venv/
│   └── bin/
│       └── activate
├── app/
├── tests/
└── requirements.txt
```

uv project:

```text
my_uv_project/
├── .venv/
├── pyproject.toml
├── uv.lock
└── main.py
```

Pipenv project:

```text
my_pipenv_project/
├── Pipfile
├── Pipfile.lock
└── main.py
```

### Example Output

When a virtual environment is found:

```text
Current location: /home/user/projects/adviceAPI
Virtual environment activated successfully.
Manager: venv
Environment: .venv
--------- Checking Git status ----------
```

When no virtual environment is found:

```text
No Python virtual environment found.
```

The project can still be accessed normally without a virtual environment.

> **Note:** The current implementation supports the standard Unix-like Python virtual environment layout using `bin/activate`. Windows-style virtual environments are not currently supported.

---

## Git Integration

After navigating into a project, `launchprj` checks whether the current directory belongs to a Git working tree.

- If it is a Git repository, it executes `git status`.
- Otherwise, it displays `Not a Git repository.`

This makes it convenient to check the current project's Git state whenever switching between projects.

---

## Design Decisions

- **Bash function:** Implemented as a function so directory changes and virtual environment activation persist in the current shell.
- **Persistent registry:** Uses a configuration file to avoid repeatedly entering project paths.
- **Absolute paths:** Stores absolute project paths to simplify project resolution.
- **Automatic environment detection:** Supports standard Python virtual environments, uv, and Pipenv.
- **Environment switching:** Deactivates an existing virtual environment before activating the next project's environment.
- **Temporary files:** Uses a temporary file when removing registry entries to avoid directly modifying the original file during the removal process.
- **Separation of responsibilities:** Focuses on project navigation and environment preparation rather than application execution.

---

## Future Improvements

Potential enhancements include:

- Automated testing using [Bats](https://github.com/bats-core/bats-core) (Bash Automated Testing System).
- Improved virtual environment management and edge-case handling.
- [ShellCheck](https://www.shellcheck.net/) integration for static analysis.
- Additional input validation and error handling.
