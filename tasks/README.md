# Elara: Context Generator

The Context Generator is a tool designed to scrape environment data and project state into a consolidated Markdown file. It utilizes Jinja2 templates to combine shell command outputs, file contents, and structured YAML data into a final document.

## Setup

* **Python**: 3.9+ recommended.
* **Dependencies**: Install the required libraries via `pip install -r requirements.txt`.
    * `jinja2`: Template engine.
    * `PyYAML`: YAML parser.

### Environment 

The script executes shell commands and API calls that may require authentication. Ensure the following variables are set in your session:

```bash
export MSSQL_USER="<mssql-user>"
export MSSQL_PASSWORD="<mssql-password>"
export JENKINS_USERNAME="<username>"
export JENKINS_PASSWORD="<password>"
export ARTIFACTORY_USERNAME="<username>"
export ARTIFACTORY_PASSWORD="<password>"
```

## Structure

- `blocks/`: Markdown snippets
- `board/`: Task board, phase templates and archive.
- `tasks/`: Task templates.
- `tools/`: Task tools.
- `main.py`: Jinja2 template extensions and CLI entrypoint.
- `main.yaml`: Task variables.
- `main.md.j2`: Template entrypoint.

## Extensions

### Extension: Standard

* `annotations(path, tags, strategy)`: Load a list of source files whose docstrings are tagged with `@tag`.
* `md(path, modifications)`: Load Markdown file and apply modifications
* `file(path)`: Load file into template.
* `command(cmd)`: Return the output text of a shell command.
* `markdown(path)`: List of Markdown files in a directory.
* `typehint(path)`: Infer the Markdown typehint of file.
* `yaml(path)`: List of YAML files in a directory.
* `now()`: Current date and time.

**Detailed Spec: annotations(path, tags, strategy)**

Scans a directory for any source files that have a `@tag` annotation in their docstrings.

* Arguments:
    * `path`: Absolute path to scan.
    * `tags`: List of query annotations. 
    * `strategy`: Logic applied to the queried source code to filter the results. 
        * If `strategy == 'OR'`, then source code where any of the `tags` are matched is returned.
        * If `strategy == 'AND'`, then source code where all of the `tags` are matched is returned.  

### Extension: Project

- `dumps(path)`: Load the content of the latest state dump file in `src/data/dumps/*`.
- `logs(path)`: Load the logs from the latest session in `src/data/logs/*`.

## Quickstart

1. Adjust variables in `main.yaml`.
2. Generate prompt with `python prompts/main.py`