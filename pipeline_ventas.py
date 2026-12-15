import os
import sys
import time
import subprocess
import requests

from pathlib import Path
from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env", override=True)

from prefect import flow, task, get_run_logger

AIRBYTE_URL = os.environ["AIRBYTE_API_URL"].rstrip("/")
CONNECTION_ID = os.environ["AIRBYTE_CONNECTION_ID"]


@task(name="01 - Autenticacion Airbyte")
def autenticar_airbyte():
    respuesta = requests.post(
        AIRBYTE_URL + "/applications/token",
        json={
            "client_id": os.environ["AIRBYTE_CLIENT_ID"],
            "client_secret": os.environ["AIRBYTE_CLIENT_SECRET"],
            "grant-type": "client_credentials"
        },
        timeout=30
    )

    respuesta.raise_for_status()
    return respuesta.json()["access_token"]


@task(name="02 - Sincronizacion MySQL MotherDuck")
def sincronizar_airbyte(token):
    logger = get_run_logger()

    respuesta = requests.post(
        AIRBYTE_URL + "/jobs",
        headers={"Authorization": "Bearer " + token},
        json={
            "connectionId": CONNECTION_ID,
            "jobType": "sync"
        },
        timeout=60
    )

    respuesta.raise_for_status()
    job_id = respuesta.json()["jobId"]

    logger.info("Sincronizacion iniciada. Job ID: %s", job_id)

    return job_id


@task(name="03 - Verificar sincronizacion Airbyte")
def verificar_sincronizacion(token, job_id):
    logger = get_run_logger()

    limite = time.monotonic() + 900

    while time.monotonic() < limite:

        respuesta = requests.get(
            AIRBYTE_URL + "/jobs/" + str(job_id),
            headers={"Authorization": "Bearer " + token},
            timeout=30
        )

        respuesta.raise_for_status()
        datos = respuesta.json()
        estado = datos["status"].lower()

        logger.info("Estado Airbyte: %s", estado)

        if estado == "succeeded":
            logger.info("Sincronizacion exitosa.")
            return

        if estado in ("failed", "cancelled", "incomplete"):
            raise RuntimeError(
                "Sincronizacion fallida: " + estado
            )

        time.sleep(10)

    raise TimeoutError("Tiempo maximo de sincronizacion excedido.")


def ejecutar_dbt(*argumentos):
    logger = get_run_logger()

    dbt_exe = Path(sys.executable).parent / "dbt.exe"

    proceso = subprocess.run(
        [str(dbt_exe), *argumentos],
        cwd=BASE_DIR,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=900
    )

    logger.info(proceso.stdout)

    if proceso.returncode != 0:
        logger.error(proceso.stderr)
        raise RuntimeError("Error durante la ejecucion de dbt.")


@task(name="04 - Ejecutar main_staging")
def transformar_staging():
    ejecutar_dbt("run", "--select", "path:models/main_staging")


@task(name="05 - Ejecutar main_marts")
def transformar_marts():
    ejecutar_dbt("run", "--select", "path:models/main_marts")


@task(name="06 - Conciliacion financiera")
def verificar_calidad():
    ejecutar_dbt("test", "--select", "test_conciliacion_financiera")


@flow(name="Pipeline Ventas y Cobranzas Tarea 7")
def pipeline_ventas():
    logger = get_run_logger()

    logger.info("Inicio del pipeline de ventas.")

    token = autenticar_airbyte()
    job_id = sincronizar_airbyte(token)

    verificar_sincronizacion(token, job_id)

    transformar_staging()
    transformar_marts()
    verificar_calidad()

    logger.info("Pipeline finalizado correctamente.")


if __name__ == "__main__":
    pipeline_ventas()
