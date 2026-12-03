"""Ejecuta un notebook en el entorno actual y conserva el resultado y las salidas de texto."""
import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import sys

import nbformat
from nbclient import NotebookClient

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("notebook", type=Path)
    parser.add_argument("--workdir", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    workdir = args.workdir.resolve()
    workdir.mkdir(parents=True, exist_ok=True)
    if args.out.exists():
        parser.error("--out ya existe. Use una ruta nueva para conservar la corrida.")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    os.environ["FARMACIA_WORKDIR"] = str(workdir)
    os.environ.setdefault("MPLBACKEND", "module://matplotlib_inline.backend_inline")
    nb = nbformat.read(args.notebook, as_version=4)
    for cell in nb.cells:
        if cell.cell_type == "code":
            cell.outputs = []
            cell.execution_count = None

    log = args.out.with_suffix(".log")
    if log.exists():
        parser.error("El log ya existe. Use una ruta nueva.")
    begin = datetime.now(timezone.utc).isoformat()
    print(f"Inicio UTC: {begin}", flush=True)
    try:
        client = NotebookClient(
            nb, timeout=1800, kernel_name="python3",
            resources={"metadata": {"path": str(workdir)}},
            record_timing=True
        )
        client.execute()
        status = "completa"
    except Exception:
        status = "fallida"
        raise
    finally:
        with log.open("x", encoding="utf-8") as stream:
            print(f"Inicio UTC: {begin}", file=stream)
            for index, cell in enumerate(nb.cells):
                if cell.cell_type != "code" or cell.execution_count is None:
                    continue
                print(f"\nCelda {index} | ejecución {cell.execution_count}", file=stream)
                print(json.dumps(cell.metadata.get("execution", {})), file=stream)
                for output in cell.outputs:
                    if output.output_type == "stream":
                        print(output.text.replace(str(workdir), "<FARMACIA_WORKDIR>"), file=stream)
                        output.text = output.text.replace(str(workdir), "<FARMACIA_WORKDIR>")
                    elif output.output_type == "error":
                        print(output.ename, output.evalue, file=stream)
            print(f"\nEstado: {status} | Fin UTC: {datetime.now(timezone.utc).isoformat()}", file=stream)
        nb.metadata["ejecucion_ef"] = {"inicio_utc": begin, "estado": status}
        with args.out.open("x", encoding="utf-8") as destination:
            nbformat.write(nb, destination)
        print(f"Estado: {status} | {args.out.name}", flush=True)
    return 0

if __name__ == "__main__":
    sys.exit(main())
