"""Write the BCB decisions effective in the evaluation window to stdout."""
import csv
import sys
from collect import fetch


def decisions():
    url = "https://www.bcb.gov.br/api/servico/sitebcb/historicotaxasjuros"
    for row in fetch(url)["conteudo"]:
        effective = row["DataInicioVigencia"]
        if effective and "2016-01" <= effective[:7] <= "2025-12":
            yield (int(row["NumeroReuniaoCopom"]), row["DataReuniaoCopom"][:10],
                   effective[:10], row["MetaSelic"])


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(["meeting", "decision_date", "effective_date", "target"])
    writer.writerows(sorted(decisions()))
