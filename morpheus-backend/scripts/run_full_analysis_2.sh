#!/bin/bash
set -euxo pipefail

BASE_DIR=$(pwd)
TACOCO_DIR="$BASE_DIR/extras/tacoco"
PARSER_JAR="$BASE_DIR/extras/java-method-parser"

# 1. Configuración de Entorno
. ./venv/bin/activate 

export TACOCO_HOME="$TACOCO_DIR"
export PARSER_HOME="$PARSER_JAR"

# Usamos Java 8
export JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
export PATH=$JAVA_HOME/bin:$PATH

# Limpiamos MAVEN_OPTS para que Tacoco gestione sus propios agentes
unset MAVEN_OPTS

IDENTIFIER=20211218
COV=coverage_fix
DB=databases
STATIC=static

HOME_DIR="$BASE_DIR/data_out_lang_fix"
COVERAGE_DIR=$HOME_DIR/$COV
DATABASE_DIR=$HOME_DIR/$DB/$IDENTIFIER
STATIC_DIR=$HOME_DIR/$STATIC/$IDENTIFIER

# Configuración del Proyecto
project_name=commons-lang
project_url=https://github.com/apache/commons-lang
local_repo_path="$COVERAGE_DIR/$project_name"

# Limpieza
rm -rf "$COVERAGE_DIR"
rm -rf "$DATABASE_DIR"
rm -rf "$STATIC_DIR"

mkdir -p "$COVERAGE_DIR"
mkdir -p "$DATABASE_DIR"
mkdir -p "$STATIC_DIR"

trap "kill 0" EXIT

echo "🔧 Preparando repositorio local..."

# 2. Clonado Manual y Checkout
cd "$COVERAGE_DIR"
git clone "$project_url"
cd "$project_name"

# Checkout a la versión 3.9
git checkout commons-lang-3.9

echo "🩹 Parcheando pom.xml (Estrategia de Propiedades)..."

# CORRECCIÓN 1: Cambiar la PROPIEDAD de versión, no solo el plugin.
# Commons-lang usa una propiedad para definir la versión de surefire.
# La cambiamos a 2.17 (genera XML limpio sin 'hostname').
sed -i 's/<commons.surefire.version>.*<\/commons.surefire.version>/<commons.surefire.version>2.17<\/commons.surefire.version>/g' pom.xml

# CORRECCIÓN 2: Eliminar argLine para evitar conflictos de memoria con Tacoco
sed -i '/<argLine>/d' pom.xml

# Verificación visual en el log
echo "Verificando cambio de versión:"
grep "commons.surefire.version" pom.xml

# Compilación previa para asegurar dependencias
mvn clean test-compile -Drat.skip=true -Dmaven.javadoc.skip=true

echo "✅ Repositorio local preparado en: $(pwd)"
cd "$BASE_DIR"

echo "🔍 Iniciando análisis con Matrix..."
matrix analyze "$local_repo_path" "$COVERAGE_DIR" --commits 1

echo "📄 Generando project.json compatible..."
echo "{\"project_name\": \"$project_name\"}" > "$local_repo_path/project.json"

echo "💾 Creando base de datos..."
matrix db --project "$local_repo_path" "$DATABASE_DIR/$project_name.sqlite"

echo "📂 Extrayendo datos (incluyendo diagramas)..."
# Morpheus genera visualizaciones similares a las del paper aquí
matrix extract "$DATABASE_DIR/$project_name.sqlite" "$STATIC_DIR/$project_name"

echo "✅ Proceso finalizado. Revisa: $STATIC_DIR/$project_name"