# Morpheus tools

## Install

Requirements:

- python3.10
- sqlite3

Steps to install tools

```
python3 -m virtualenv venv/ -p <path-to-python3.10>
pip install -e .
```

To gather data also the following two tools need to be installed and provided in the configured in the [`.env` config file](.env):

- [tacoco](https://github.com/spideruci/tacoco/): follow instructions in repo to make sure it can compile
- [java-method-parser](https://github.com/kajdreef/java-method-parser)
- java jdk 8 or above
- maven
- (and gradel if you want to analyze gradle projects)

Note: Tacoco makes use of [Primitive-Hamcrest](https://github.com/spideruci/primitive-hamcrest) make sure to clone this project and run `mvn install` so it is installed for tacoco.

## Usage

After installing the tool can be run using just the `matrix` command.

```
$ matrix --help
usage: Matrix [-h] {analyze,db,server,extract} ...

Collection of tools used to analyze, store, and serve the historical coverage data for the morpheus visualization.

positional arguments:
  {analyze,db,server,extract}
    analyze             Obtain historical coverage data from repository.
    db                  Create database with morpheus coverage data.
    server              Start server
    extract             Extract Morpheus coverage data from databse

options:
  -h, --help            show this help message and exit
```

NOTES for the analyze commands:

- Location of analysis tools, [Tacoco](https://github.com/spideruci/tacoco/) and [java method parser](https://github.com/kajdreef/java-method-parser), are configured in the `.env` file.

### analyze

Example command to get the coverage of all tagged commits for jpacman-framework: `matrix analyze https://github.com/SERG-Delft/jpacman-framework.git  ./historical-coverage-json --tags -1`

### db

After coverage data has been obtained we can create a database out of all the data to make querying easier:

- `matrix db --all ./historical-data-json/ ./history.sqlite`
- `matrix db --project ./historical-data-json/jpacman-framework/ ./history-jpacman-framework.sqlite`

### extract

Turning the database into static json files

`matrix extract ./history-jpacman-framework.sqlite ./history-static/`

### server

`matrix server ./history-jpacman-framework.sqlite --port 8080 --host 127.0.0.1`

## ToDo:

- Automaticaly remove unnecessary files:
  - coverage.{json,exec,err,log}
- What steps do we need to compile/test-compile project
  - most projects: compile -> test-compile
  - Guava: install needs to be performed?
    - Add flag to do install first?
- Catch when unique methods/tests occur, rollback what has been inserted and stop program
  - Why? Allowing us to fix mistakes and try to run the tool again it becomes easier to reproduce.
  - Database is still useless though.

```bash
# 1. Exportar variables (USANDO export) y apuntando al JAR
export TACOCO_HOME=/home/shinji/Escritorio/Proyectos/morpheus-backend/extras/tacoco
# Apunta solo a la carpeta raíz
export PARSER_HOME=/home/shinji/Escritorio/Proyectos/morpheus-backend/extras/java-method-parser

# 2. Asegurar Java 11 (para dbcp)
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk
export PATH=$JAVA_HOME/bin:$PATH

# 3. Ejecutar Análisis
matrix analyze https://github.com/apache/commons-dbcp.git ./data_output --commits 1

matrix analyze https://github.com/apache/commons-dbcp.git ./data_output --commits 300


# Nota: Fíjate si la carpeta dentro de data_output se llama "commons-dbcp" o "commons-dbcp.git"
# Según tus logs anteriores, parece que le pone .git al final.

matrix db --project ./data_output/commons-dbcp ./history.sqlite

# Esto creará la carpeta www_data
matrix extract ./history.sqlite ./www_data


matrix db --all ./data_out2/ ./history2.sqlite

matrix db --project ./data_out2/commons-dbcp ./history.sqlite

yarn install

export NODE_OPTIONS=--openssl-legacy-provider
yarn start
```
