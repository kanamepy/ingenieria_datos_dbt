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

---

# Tarea Clase 6 - Calidad de datos con dbt

## Objetivo

Implementar pruebas automatizadas de calidad de datos
y documentar los modelos desarrollados en la Clase 5,
utilizando dbt Core y dbt-expectations.

## Paquetes instalados

- metaplane/dbt_expectations: 0.10.10
- godatadriven/dbt_date: 0.21.0

La instalacion se realizo mediante packages.yml
y el comando dbt deps.

## Documentacion de modelos

| Capa | Modelos | Columnas documentadas |
|---|---:|---:|
| Staging | 3 | 20 |
| Intermediate | 1 | 12 |
| Marts | 4 | 27 |
| Total | 8 | 59 |

Archivos de documentacion:

- models/staging/_staging.yml
- models/intermediate/_intermediate.yml
- models/marts/_marts.yml

## Pruebas genericas

| Tipo de prueba | Cantidad | Resultado |
|---|---:|---|
| unique | 4 | PASS |
| not_null | 6 | PASS |
| relationships | 2 | PASS |
| accepted_values | 1 | PASS |
| Total | 13 | PASS |

## Pruebas dbt-expectations

1. Tamano del repositorio mayor o igual a cero.
2. Experiencia base del Pokemon mayor o igual a cero.
3. Altura del Pokemon mayor a cero.
4. Peso del Pokemon mayor a cero.
5. Existencia de al menos un registro en fact_releases.

Total: 5 pruebas ejecutadas y aprobadas.

## Singular tests personalizados

| Archivo | Control |
|---|---|
| test_releases_reconciliation.sql | Conciliacion de cantidades entre origen y destino. |
| test_release_dates.sql | Consistencia de fechas de publicacion. |
| test_pokemon_conversions.sql | Conversion de altura y peso. |

Total: 3 pruebas ejecutadas y aprobadas.

## Incidencia INC-001

Durante la primera ejecucion de dbt build,
la prueba test_release_dates detecto dos registros
que incumplian el criterio inicialmente establecido.

Los registros identificados fueron:

- Release ID: 80131791 - v0.40.15
- Release ID: 48212786 - v0.29.10-alpha

En ambos casos, la fecha de publicacion era anterior
a la fecha informada en el campo created_at.

### Investigacion

Se revisaron los registros y la documentacion oficial
de GitHub para comprender el significado de los campos.

El campo created_at corresponde a la fecha del commit
asociado al lanzamiento y no necesariamente a la fecha
de creacion de la publicacion.

### Accion correctiva

Se redefinio la prueba para verificar que:

- Las publicaciones que no sean borradores tengan
  una fecha de publicacion.
- La fecha de publicacion no sea futura.

No se eliminaron registros, no se modificaron los datos
originales y no se desactivaron las pruebas.

Referencia oficial:
https://docs.github.com/en/rest/releases/releases

## Resultados de ejecucion

| Indicador | Ejecucion inicial | Ejecucion final |
|---|---:|---:|
| PASS | 15 | 29 |
| WARN | 0 | 0 |
| ERROR | 1 | 0 |
| SKIP | 13 | 0 |
| TOTAL | 29 | 29 |

## Resultados finales

- Modelos ejecutados correctamente: 8.
- Tests genericos aprobados: 13.
- Tests dbt-expectations aprobados: 5.
- Singular tests aprobados: 3.
- Total de pruebas aprobadas: 21.
- Modelos documentados: 8.
- Columnas documentadas: 59.
- Tiempo de ejecucion: 15.53 segundos.

Resultado final de dbt build:

    PASS=29 WARN=0 ERROR=0 SKIP=0 TOTAL=29

## Cumplimiento de la consigna

| Requisito | Solicitado | Obtenido |
|---|---:|---:|
| dbt-expectations instalado | Si | Si |
| Tests genericos | 5 | 13 |
| Tests dbt-expectations | 3 | 5 |
| Singular tests | 2 | 3 |
| Modelos documentados | Todos | 8 de 8 |
| Captura del DAG | Si | Si |
| Ejecucion exitosa de dbt build | Si | Si |

## DAG actualizado

![DAG Tarea 6](evidencias/DAG_TAREA_6.png)

## Comandos de ejecucion

    dbt deps
    dbt parse
    dbt ls --resource-type test
    dbt build
    dbt docs generate
    dbt docs serve --port 8081

## Seguridad

Las credenciales de MotherDuck se administran mediante
variables de entorno y no se incluyen en el repositorio.

## Conclusion personal

Esta actividad me permitio comprender la importancia de
automatizar los controles de calidad de datos y conocer
el significado de la informacion antes de definir una
regla de validacion.

Desde mi experiencia trabajando con SAP FI (Contabilidad
Financiera), pude relacionar lo aprendido con los procesos
de conciliacion contable.

Por ejemplo, cuando comparamos los importes de dos
documentos y encontramos diferencias, no necesariamente
significa que los datos sean incorrectos.

Estas diferencias pueden deberse al tipo de cambio,
la moneda del documento, el redondeo de decimales
o incluso a la comparacion de un importe neto con
un importe que incluye IVA.

Antes de concluir que existe un error, es necesario
investigar si estamos comparando datos equivalentes
y si el criterio de validacion fue definido correctamente.

Algo similar ocurrio durante esta practica con dbt.
Una prueba detecto dos registros con diferencias entre
las fechas de creacion y publicacion.

Luego de investigar el significado de los campos de
GitHub, identificamos que la regla de validacion
inicialmente definida no era la adecuada.

Corregimos el criterio de aceptacion sin modificar ni
eliminar los datos originales y logramos ejecutar
correctamente los ocho modelos y las 21 pruebas.

Considero que estas herramientas pueden ser muy utiles
en mi ambito laboral para automatizar conciliaciones
contables, detectar inconsistencias, verificar la
integridad de los datos y reducir el tiempo dedicado
a los controles manuales.

