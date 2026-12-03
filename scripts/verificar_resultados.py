"""Contrasta resultados agregados, repeticiones, pruebas y salidas del notebook."""
from argparse import ArgumentParser
from collections import defaultdict
import csv
import hashlib
import json
from math import isclose
from pathlib import Path
from statistics import mean, median, stdev

def read_csv(path):
    with path.open(encoding='utf-8-sig', newline='') as stream:
        return list(csv.DictReader(stream))

def approx(actual, expected):
    if not isclose(float(actual), float(expected), rel_tol=1e-10, abs_tol=1e-10):
        raise ValueError(f'No coincide: {actual} frente a {expected}')

def compare_metrics(folder, raw, summarised, expected_counts, declared):
    by_case = defaultdict(list)
    for row in read_csv(folder/raw):
        by_case[row['escenario']].append(row)
    assert set(by_case) == set(expected_counts)
    summary = {r['escenario']:r for r in read_csv(folder/summarised)}
    assert set(summary) == set(by_case)
    json_summary = {r['escenario']:r for r in declared}
    assert set(json_summary) == set(by_case)
    for key, records in by_case.items():
        assert sorted(int(r['repeticion']) for r in records) == [1, 2, 3]
        assert all(r['correcto'].lower() == 'true' for r in records)
        assert all(int(r['filas']) == expected_counts[key] for r in records)
        seconds = [float(r['segundos']) for r in records]
        assert min(seconds) > 0
        for r in records:
            approx(r['filas_s'], int(r['filas'])/float(r['segundos']))
        expected = {
            'n': 3, 'filas': expected_counts[key], 'mediana_s': median(seconds),
            'media_s': mean(seconds), 'sd_s': stdev(seconds),
            'min_s': min(seconds), 'max_s': max(seconds),
            'cv_pct': 100*stdev(seconds)/mean(seconds),
            'filas_por_s_mediana': expected_counts[key]/median(seconds)
        }
        for field,value in expected.items():
            approx(summary[key][field], value)
            approx(json_summary[key][field], value)

def check(data, notebook):
    r = json.loads((data/'resultados.json').read_text(encoding='utf-8'))
    q = r['calidad']
    n, pagadores = q['filas_originales'], q['pagadores_monto_valido']
    assert n == 337690 and pagadores == 95576
    anual = read_csv(data/'anual.csv')
    assert sum(int(a['n_pagadores']) for a in anual) == pagadores
    assert sum(int(f['filas']) for f in read_csv(data/'fichas.csv')) == n
    for i,(record,snapshot) in enumerate(zip(anual,r['anual'],strict=True)):
        for f in ('ANIO','n_pagadores','meses','media_muestral','mediana_muestral',
                  'media_ponderada_soles','porcentaje_pago_ponderado'):
            approx(record[f],snapshot[f])
        if i:
            prior = float(anual[i-1]['media_ponderada_soles'])
            approx(record['variacion_nominal_pct'], 100*(float(record['media_ponderada_soles'])/prior-1))
    territory,monthly = read_csv(data/'territorio.csv'),read_csv(data/'mensual.csv')
    assert len(monthly)==36 and len(territory)==75
    for row in anual:
        assert int(row['n_pagadores']) == sum(int(x['n']) for x in territory if x['ANIO']==row['ANIO'])
        assert int(row['n_pagadores']) == sum(int(x['n']) for x in monthly if x['ANIO']==row['ANIO'])
    compare_metrics(data,'experimentos.csv','resumen_experimentos.csv',
                    {k:pagadores for k in ('DF-P2','DF-P4','DF-P8','RDD-P4')},r['experimentos'])
    compare_metrics(data,'escala.csv','resumen_escala.csv',
                    {f'ESC-{k}':pagadores*k for k in (1,4,8)},r['escala'])
    tests=read_csv(data/'pruebas.csv')
    assert [x['id'] for x in tests] == [f'T{i:02}' for i in range(1,8)]
    assert all(x['resultado'].lower()=='true' for x in tests)
    nb=json.loads(notebook.read_text(encoding='utf-8'))
    code=[x for x in nb['cells'] if x['cell_type']=='code']
    assert [x['execution_count'] for x in code] == list(range(1,16))
    assert not any(o['output_type']=='error' for x in code for o in x['outputs'])
    assert sum('image/png' in o.get('data',{}) for x in code for o in x['outputs']) == 7
    text='\n'.join(''.join(o.get('text',[])) for x in code for o in x['outputs'])
    conclusions=(data/'conclusiones.txt').read_text(encoding='utf-8').splitlines()
    assert all(line in text for line in conclusions if line.strip())
    assert len(list(data.glob('F*.png')))==7
    base_result=r.get('conciliacion')
    if base_result:
        assert base_result['grupos']==75 and base_result['filas']==pagadores
        assert r['anual'][0]['variacion_nominal_pct'] is None
    return {'filas':n,'pagadores':pagadores,'grupos':len(territory),'repeticiones':21,'pruebas':7,'graficos':7}

def verify_hashes(folder,manifest):
    records=json.loads(manifest.read_text(encoding='utf-8'))
    for file,reference in records.items():
        target=folder/file
        assert target.is_file(), file
        assert hashlib.sha256(target.read_bytes()).hexdigest()==reference, file

if __name__=='__main__':
    parser=ArgumentParser(description=__doc__)
    parser.add_argument('resultados',type=Path)
    parser.add_argument('notebook',type=Path)
    args=parser.parse_args()
    print(json.dumps(check(args.resultados,args.notebook),ensure_ascii=False,indent=2))
