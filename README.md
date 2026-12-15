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


---

# Tarea Clase 7 - Pipeline de Ventas y Cobranzas

## Objetivo

Implementar un pipeline automatizado de ingenieria
de datos para el analisis de facturacion y cobranzas,
integrando MySQL, Airbyte, MotherDuck, dbt, Prefect
y Metabase.

## Arquitectura de la solucion

MySQL -> Airbyte -> MotherDuck RAW -> dbt Staging
-> dbt Marts -> Metabase

Prefect se utiliza para orquestar la extraccion,
carga, transformacion y conciliacion financiera.

## Herramientas utilizadas

- MySQL
- Docker
- Airbyte
- MotherDuck
- Python 3.12.10
- dbt Core 1.12.8
- dbt-duckdb 1.11.1
- Prefect 3.9.8
- python-dotenv 1.2.4
- requests 2.34.2
- Metabase
- Git y GitHub

## Fuente de datos MySQL

Se utilizaron datos de un escenario academico
de facturacion y cobranzas.

| Tabla | Registros |
|---|---:|
| clientes | 10 |
| productos | 10 |
| facturas | 120 |
| detalle_facturas | 360 |
| cobranzas | 90 |
| Total | 590 |

Scripts de base de datos:

- crear_tablas.sql
- cargar_datos.sql

## Integracion con Airbyte

Conexion: MySQL_Ventas -> MotherDuck

Las cinco tablas fueron sincronizadas correctamente
en el esquema RAW de la base ingenieria_datos.

## Transformaciones con dbt

### Esquema main_staging

- stg_clientes
- stg_productos
- stg_facturas
- stg_detalle_facturas
- stg_cobranzas

### Esquema main_marts

- dim_cliente
- dim_producto
- dim_fecha_ventas
- fact_ventas
- fact_cuentas_por_cobrar

Se implementaron cinco vistas Staging y cinco
tablas Marts.

El modelo fact_ventas trabaja a nivel de detalle
de factura, mientras que fact_cuentas_por_cobrar
trabaja a nivel de factura, evitando duplicar
los importes de las cobranzas.

## Orquestacion con Prefect

Archivo principal: pipeline_ventas.py

| Tarea | Descripcion | Resultado |
|---|---|---|
| 01 | Autenticacion Airbyte | Completed |
| 02 | Iniciar sincronizacion | Completed |
| 03 | Verificar sincronizacion | Completed |
| 04 | Ejecutar main_staging | Completed |
| 05 | Ejecutar main_marts | Completed |
| 06 | Conciliacion financiera | Completed |

Flujo: Pipeline Ventas y Cobranzas Tarea 7

- Ejecucion: muscular-kakapo.
- Tareas completadas: 6 de 6.
- Duracion: 4 minutos y 11 segundos.
- Estado final: Completed.

## Calidad y conciliacion de datos

Se incorporo la prueba personalizada:

tests/test_conciliacion_financiera.sql

Esta prueba compara los importes del esquema RAW
con los resultados de la tabla analitica
fact_cuentas_por_cobrar.

Resultado de la prueba: PASS.

## Resultados financieros

Todos los importes se expresan en guaranies (PYG).

| Indicador | Importe |
|---|---:|
| Cantidad de facturas | 120 |
| Importe neto | 199908000 |
| IVA | 19990800 |
| Total facturado | 219898800 |
| Total cobrado | 137359750 |
| Saldo pendiente | 82539050 |
| Diferencia de conciliacion | 0 |

## Dashboard de Metabase

Nombre: Gestion de Facturacion y Cobranzas T7

Visualizaciones implementadas:

1. Total facturado.
2. Total cobrado.
3. Saldo pendiente.
4. Distribucion de cobranzas.
5. Evolucion mensual de facturacion.

Filtros dinamicos:

- Periodo de facturacion.
- Cliente.

Ambos filtros fueron vinculados a las cinco
visualizaciones.

## Pruebas funcionales y conciliacion

| Escenario | Facturado | Cobrado | Pendiente |
|---|---:|---:|---:|
| Sin filtros | 219898800 | 137359750 | 82539050 |
| Cliente 001 | 13186800 | 8208750 | 4978050 |
| Intervalo de fechas | 1032900 | 1032900 | 0 |
| Cliente 001 e intervalo | 1032900 | 1032900 | 0 |

Intervalo probado: 01/03/2001 al 01/01/2026.

Los cuatro escenarios fueron contrastados mediante
consultas SQL independientes en MotherDuck.

Resultado: 12 de 12 importes coincidentes.

Tambien se verifico el restablecimiento de los
valores originales al eliminar los filtros.

Se verificaron las opciones de exportacion de
resultados en CSV, XLSX y JSON.

## Configuracion y reproduccion

Instalar las dependencias:

    python -m pip install -r requirements.txt

Preparar las tablas y los datos en MySQL.

Configurar la conexion de Airbyte con MotherDuck.

Configurar profiles.yml de dbt fuera del repositorio.

Crear el archivo de configuracion local:

    Copy-Item .env.example .env

Completar las variables con credenciales propias.

Instalar los paquetes de dbt:

    dbt deps

Iniciar Prefect en una terminal independiente:

    prefect server start

Ejecutar el pipeline desde otra terminal con el
entorno virtual activado:

    python pipeline_ventas.py

Acceder a Prefect:

http://127.0.0.1:4200

Acceder a Metabase, una vez instalado y configurado:

http://localhost:3000

Las visualizaciones y los filtros de Metabase
se configuran desde su interfaz grafica.

## Seguridad

- El archivo .env permanece excluido de Git.
- El archivo .env.example no contiene credenciales.
- Las credenciales se administran mediante
  variables de entorno.
- Metabase utiliza un token de solo lectura.
- Prefect y dbt requieren acceso de lectura
  y escritura para las transformaciones.

## Incidencias tecnicas

Durante la configuracion de Airbyte se identificaron
caracteres de control ANSI en las credenciales
recuperadas mediante abctl.

Se limpiaron estos caracteres y se verifico
la autenticacion mediante una respuesta HTTP 200.

Durante la ejecucion de Prefect se registro
una excepcion ConnectionResetError (WinError 10054).

El pipeline continuo su ejecucion y finalizo
en estado Completed con las seis tareas exitosas.

La causa raiz de esta excepcion no fue determinada.

## Conclusion personal

Esta actividad me permitio comprender el proceso
completo de ingenieria de datos, desde la extraccion
hasta la presentacion de indicadores financieros.

Desde mi experiencia trabajando con SAP, pude
relacionar esta practica con los procesos de
facturacion, cuentas por cobrar y conciliacion
financiera.

La automatizacion mediante Prefect permite reducir
la intervencion manual y controlar la ejecucion
de las distintas etapas del pipeline.

Considero que la integracion de estas herramientas
puede ser de gran utilidad para automatizar
conciliaciones, detectar inconsistencias y facilitar
la toma de decisiones mediante indicadores
gerenciales.


## Evidencias de la Tarea 7

### Sincronizacion con Airbyte

![Airbyte](evidencias/TAREA_7/01_AIRBYTE_SINCRONIZACION.png)

### Conciliacion financiera con dbt

![dbt](evidencias/TAREA_7/02_DBT_CONCILIACION.png)

### Pipeline automatizado con Prefect

![Prefect](evidencias/TAREA_7/03_PREFECT_PIPELINE.png)

### Dashboard de Metabase

![Dashboard](evidencias/TAREA_7/04_METABASE_DASHBOARD.png)

### Pruebas funcionales

- [Filtro Cliente](evidencias/TAREA_7/05_FILTRO_CLIENTE.png)
- [Filtro Periodo](evidencias/TAREA_7/06_FILTRO_PERIODO.png)
- [Filtros combinados](evidencias/TAREA_7/07_FILTROS_COMBINADOS.png)

### Conciliacion final MotherDuck - Metabase

![Conciliacion](evidencias/TAREA_7/08_CONCILIACION_FINAL.png)

