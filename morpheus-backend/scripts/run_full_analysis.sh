#!/bin/bash
set -euxo pipefail

BASE_DIR=$(pwd)
TACOCO_DIR="$BASE_DIR/extras/tacoco"
PARSER_JAR="$BASE_DIR/extras/java-method-parser"

. ./venv/bin/activate 

IDENTIFIER=20211218
COV=coverage2
DB=databases
STATIC=static

HOME_DIR=/home/shinji/Escritorio/Proyectos/morpheus-backend/data_out3
COVERAGE_DIR=$HOME_DIR/$COV
DATABASE_DIR=$HOME_DIR/$DB/$IDENTIFIER
STATIC_DIR=$HOME_DIR/$STATIC/$IDENTIFIER

project_url=https://github.com/serg-delft/jpacman-framework
project=jpacman-framework

# Make sure the output directories exists.
mkdir -p "$COVERAGE_DIR"
mkdir -p "$DATABASE_DIR"
mkdir -p "$STATIC_DIR"

trap "kill 0" EXIT

matrix analyze "$project_url" $COVERAGE_DIR --commits 300
matrix db --project "$COVERAGE_DIR/$project" "$DATABASE_DIR/$project.sqlite"
matrix extract "$DATABASE_DIR/$project.sqlite" "$STATIC_DIR/$project"

