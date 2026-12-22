"""Rebuild the monthly BCB snapshot to stdout. Python 3.10+ and curl."""
import csv
import json
import subprocess
import sys
from datetime import date, datetime
from urllib.parse import quote

def fetch(url):
    return json.loads(subprocess.check_output(
        ["curl", "--fail", "--silent", "--show-error", "--location",
         "--retry", "3", "--max-time", "60", url]))

def monthly(pairs):
    # The services do not promise a particular row order.
    result = {}
    seen = set()
    for day, value in sorted(pairs):
        if day in seen or value is None:
            raise ValueError(f"Duplicate or missing reading on {day}")
        seen.add(day)
        result[day.isoformat()[:7]] = (day, value)
    return result

def sgs(code):
    for start, end in [(2004, 2012), (2013, 2021), (2022, 2025)]:
        url = (f"https://api.bcb.gov.br/dados/serie/bcdata.sgs.{code}/dados"
               f"?formato=json&dataInicial=01/01/{start}&dataFinal=31/12/{end}")
        for row in fetch(url):
            yield datetime.strptime(row['data'], '%d/%m/%Y').date(), row['valor']

def focus():
    condition = "Indicador eq 'IPCA' and baseCalculo eq 0 and Data ge '2004-01-01' and Data le '2025-12-31'"
    url = ("https://olinda.bcb.gov.br/olinda/servico/Expectativas/versao/v1/odata/"
           "ExpectativasMercadoInflacao12Meses?$filter=" + quote(condition)
           + "&$select=Data,Mediana,Suavizada&$format=json&$top=20000")
    for row in fetch(url)["value"]:
        if row["Suavizada"] == "S":
            yield date.fromisoformat(row["Data"]), row["Mediana"]

if __name__ == "__main__":
    rate, activity, expected = monthly(sgs(432)), monthly(sgs(24364)), monthly(focus())
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["month","selic_date","selic","ibc_sa","focus_date","focus_12m","target"])
    # BCB, Histórico de metas. No target is used before 2007.
    targets = {2019:4.25, 2020:4, 2021:3.75, 2022:3.5, 2023:3.25, 2024:3, 2025:3}
    for year in range(2004, 2026):
        for month in range(1, 13):
            key = f"{year}-{month:02}"
            writer.writerow([key, *rate[key], activity[key][1], *expected[key],
                             targets.get(year, 4.5) if year >= 2007 else ""])
