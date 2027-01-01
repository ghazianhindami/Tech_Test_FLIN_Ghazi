from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root.parent / 'ingest_data'))

from ingest_debt_reco import extract_tables as prepare, data, rate

if __name__ == '__main__':
    for name, rows in prepare().items():
        print(name, len(rows))
