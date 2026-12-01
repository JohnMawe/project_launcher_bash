# launchprj – Bash Project Launcher

A lightweight Bash utility for managing, navigating, and preparing development projects directly from the terminal.

`launchprj` simplifies project access by allowing users to register project directories once and access them later using their registered names instead of repeatedly typing absolute paths.

When entering a project, it automatically detects and activates a supported Python virtual environment (if available) and checks the project's Git status.

---

## Features

* **Project registration:** Register projects using custom names and directory paths.
* **Project navigation:** Open registered projects using their names.
* **Direct path navigation:** Open projects using directory paths without registering them.
* **Registry management:** List, remove, and clear registered projects.
* **Automatic virtual environment detection:** Searches for `.venv`, `venv`, and `env` directories.
* **Virtual environment activation:** Automatically activates the detected Python virtual environment.
* **Git integration:** Checks Git status when entering a project.
* **Input validation:** Handles duplicate project names, invalid paths, missing arguments, and invalid options.
* **Persistent registry:** Stores registered projects in a configuration file.

---

## Requirements

* Bash shell.
* Linux, Termux, or another compatible Unix-like environment.
* Git *(optional, required only for Git status checking)*.
* Python virtual environments *(optional)*.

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
source /path/to/launcherprj/launcherprj.sh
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

| Command | Description |
| :--- | :--- |
| `launchprj PROJECT` | Open a registered project |
| `launchprj -d PATH` | Open a project using its directory path |
| `launchprj --add NAME PATH` | Register a new project |
| `launchprj --list` | List all registered projects |
| `launchprj --remove NAME` | Remove a registered project |
| `launchprj --clear` | Clear the project registry |
| `launchprj -h` | Display help information |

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

**Example output:**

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

**Example:**

```text
adviceAPI|/home/user/projects/adviceAPI
MotiveSynk|/home/user/projects/MotiveSynk
```

The registry directory and file are automatically created when they do not exist.

### Registration Rules

When registering a project:
* The specified directory must exist.
* Relative paths are converted into absolute paths.
* Project names must be unique.
* Project names and paths cannot contain the `|` separator.

---

## Python Virtual Environment Management

When a project is opened, `launchprj` automatically searches for a Python virtual environment.

It checks the following directory names in order:

1. `.venv`
2. `venv`
3. `env`

For each directory, it checks whether the following activation script exists:

```text
bin/activate
```

If a supported virtual environment is found, it is activated automatically using Bash's `source` command.

### Example Project Structure

```text
adviceAPI/
├── .venv/
│   ├── bin/
│   │   └── activate
├── app/
├── tests/
└── requirements.txt
```

### Example Output

**When a virtual environment is found:**

```text
Current location: /home/user/projects/adviceAPI
Virtual environment activated: .venv
--------- Checking Git status ----------
```

**When no virtual environment is found:**

```text
No Python virtual environment found.
```

The project can still be accessed normally without a virtual environment.

> **Note:** The current implementation supports the standard Unix-like Python virtual environment layout using `bin/activate`. Windows-style virtual environments are not currently supported.

---

## Git Integration

After navigating into a project, `launchprj` checks whether the current directory belongs to a Git working tree.

* If it **is** a Git repository, it executes:
  ```bash
  git status
  ```
* Otherwise, it displays:
  ```text
  Not a Git repository.
  ```

This makes it convenient to check the current project's Git state whenever switching between projects.

---

## Design Decisions

* **Bash function:** Implemented as a function so directory changes and virtual environment activation persist in the current shell.
* **Persistent registry:** Uses a configuration file to avoid repeatedly entering project paths.
* **Absolute paths:** Stores absolute project paths to simplify project resolution.
* **Automatic environment detection:** Supports common Python virtual environment directory conventions.
* **Temporary files:** Uses a temporary file when removing registry entries to avoid directly modifying the original file during the removal process.
* **Separation of responsibilities:** Focuses on project navigation and environment preparation rather than application execution.

---

## Future Improvements

Potential enhancements include:

* Improved virtual environment management.
