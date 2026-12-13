# Tarea Clase 5 - Transformacion de datos con dbt

## Datos academicos

- Estudiante: Vanesa Gomez Saldivar
- Materia: Introduccion a la Integracion de Datos
- Facultad Politecnica - Universidad Nacional de Asuncion

## Objetivo

Implementar un proyecto dbt utilizando los datos
extraidos mediante Airbyte y almacenados en MotherDuck.

## Herramientas utilizadas

- Python 3.12.10
- dbt Core 1.12.8
- dbt-duckdb 1.11.1
- Git
- Visual Studio Code
- Airbyte
- MotherDuck

## Fuentes de datos

- GitHub: repositories y releases.
- PokeAPI: pokemon.

## Capa Staging

- stg_github_repositories
- stg_github_releases
- stg_pokemon

## Capa Intermediate

- int_github_releases

## Capa Marts

- dim_repository
- dim_date
- fact_releases
- mart_pokemon

## Modelo seleccionado

Elegi el modelo dimensional Star Schema porque
permite organizar los datos y analizarlos desde
diferentes perspectivas.

Desde mi experiencia trabajando con SAP, considero
que esta estructura facilita el analisis de los
procesos empresariales y la reutilizacion de datos.

Para PokeAPI se implemento un mart independiente,
ya que corresponde a otro dominio de informacion.

## Resultados obtenidos

- 8 modelos ejecutados correctamente.
- 4 vistas y 4 tablas.
- PASS=8 WARN=0 ERROR=0 SKIP=0.
- 419 publicaciones de GitHub.
- 419 identificadores unicos.
- 0 claves de repositorio nulas.
- 0 claves de fecha nulas.

## DAG del proyecto

![DAG generado por dbt Docs](evidencias/DAG_TAREA_5.png)

## Configuracion

Instalar las dependencias:

    python -m pip install -r requirements.txt

Configurar profiles.yml fuera del repositorio:

    ingenieria_datos_dbt:
      target: dev
      outputs:
        dev:
          type: duckdb
          path: "md:ingenieria_datos"
          motherduck_token: "{{ env_var('DBT_ENV_SECRET_MOTHERDUCK_TOKEN') }}"
          schema: dbt_dev
          threads: 2

Configurar un token valido de MotherDuck mediante
la variable de entorno y disponer de las tablas RAW.

## Comandos de ejecucion

    dbt debug
    dbt run
    dbt docs generate
    dbt docs serve --port 8081

## Seguridad

Las credenciales se administran mediante variables
de entorno y no se incluyen en el repositorio.

## Inconvenientes y soluciones

Se presentaron problemas al copiar el token de
MotherDuck en PowerShell. Se solucionaron mediante
la lectura directa del portapapeles.

Los ocho modelos fueron verificados desde dbt.
La discrepancia de visualizacion en MotherDuck Web
queda pendiente de investigacion.
