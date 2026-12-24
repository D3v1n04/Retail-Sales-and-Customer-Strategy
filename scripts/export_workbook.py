#!/usr/bin/env python3
"""Export the original retail workbook for raw PostgreSQL import.

Place this file in the project's scripts directory and run:
    python scripts/export_workbook.py

The XLSX remains the authoritative source. Dates are serialized in ISO format,
numeric values use Python's string representation, and cell formatting is not
exported. No trimming, deduplication, or business exclusions are performed.
Missing cell values use \\N; configure PostgreSQL CSV import NULL as \\N.
"""

import argparse
import csv
import hashlib
import json
import os
from collections import Counter
from datetime import date, datetime, time, timezone
from pathlib import Path
import platform
import tempfile

import openpyxl

EXPECTED_COUNTS = {"Year 2009-2010": 525461, "Year 2010-2011": 541910}
SOURCE_HEADERS = (
    "Invoice", "StockCode", "Description", "Quantity",
    "InvoiceDate", "Price", "Customer ID", "Country",
)
CSV_HEADERS = (
    "source_file", "source_sheet", "source_row", "invoice", "stock_code",
    "description", "quantity", "invoice_date", "price", "customer_id", "country",
)
NULL_MARKER = "\\N"


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def serialize(value):
    if value is None:
        return NULL_MARKER
    if isinstance(value, datetime):
        result = value.isoformat(sep=" ")
    elif isinstance(value, (date, time)):
        result = value.isoformat()
    else:
        result = str(value)
    if result == NULL_MARKER:
        raise ValueError("A source value equals the reserved NULL marker \\N.")
    if "\x00" in result:
        raise ValueError("A source value contains a NUL character; review before import.")
    return result


def export(project_root):
    project_root = Path(project_root).resolve()
    source = project_root / "data/raw/online_retail_II.xlsx"
    output = project_root / "data/processed/invoice_lines_raw.csv"
    audit_path = project_root / "docs/source_export_audit.json"
    if not source.is_file():
        raise FileNotFoundError("Workbook not found: {}".format(source))
    for target in (output, audit_path):
        if target.exists():
            raise FileExistsError("Output already exists; no overwrite performed: {}".format(target))
        target.parent.mkdir(parents=True, exist_ok=True)

    source_hash = sha256(source)
    audit = {
        "source_file": source.name,
        "source_size_bytes": source.stat().st_size,
        "source_sha256": source_hash,
        "exported_at_utc": datetime.now(timezone.utc).isoformat(),
        "python_version": platform.python_version(),
        "openpyxl_version": openpyxl.__version__,
        "csv_columns": list(CSV_HEADERS),
        "csv_encoding": "UTF-8",
        "csv_delimiter": ",",
        "csv_null_marker": NULL_MARKER,
        "serialization": "ISO dates/times; str() numeric values; original text retained",
        "blank_row_rule": "Skip only rows where all eight source cells are None; log count and retain original row references.",
        "sheets": [],
    }
    workbook = None
    csv_temp = None
    audit_temp = None
    try:
        workbook = openpyxl.load_workbook(source, read_only=True, data_only=False)
        if set(workbook.sheetnames) != set(EXPECTED_COUNTS):
            raise ValueError("Unexpected sheet names: {!r}".format(workbook.sheetnames))
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", newline="", dir=output.parent, prefix="retail_export_", suffix=".part", delete=False) as handle:
            csv_temp = Path(handle.name)
            writer = csv.writer(handle, lineterminator="\n", quoting=csv.QUOTE_MINIMAL)
            writer.writerow(CSV_HEADERS)
            for sheet_name in workbook.sheetnames:
                sheet = workbook[sheet_name]
                reported_dimensions = sheet.calculate_dimension()
                # Read actual worksheet XML instead of trusting stored dimensions.
                sheet.reset_dimensions()
                stats = {
                    "sheet": sheet_name,
                    "reported_dimensions": reported_dimensions,
                    "expected_records": EXPECTED_COUNTS[sheet_name],
                    "exported_records": 0,
                    "fully_blank_rows_skipped": 0,
                    "missing_values_by_column": dict.fromkeys(SOURCE_HEADERS, 0),
                    "cell_types": {},
                    "excel_error_cells": 0,
                    "last_exported_source_row": None,
                }
                cell_types = Counter()
                header_seen = False
                for row_number, cells in enumerate(sheet.iter_rows(), start=1):
                    values = [cell.value for cell in cells]
                    if any(value is not None for value in values[8:]):
                        raise ValueError("Unexpected populated column after H at {} row {}".format(sheet_name, row_number))
                    values = (values[:8] + [None] * 8)[:8]
                    if row_number == 1:
                        if tuple(values) != SOURCE_HEADERS:
                            raise ValueError("Unexpected headers in {}: {!r}".format(sheet_name, values))
                        stats["headers"] = values
                        header_seen = True
                        continue
                    if all(value is None for value in values):
                        stats["fully_blank_rows_skipped"] += 1
                        continue
                    for cell in cells[:8]:
                        cell_type = getattr(cell, "data_type", "empty")
                        if cell_type == "f":
                            raise ValueError("Formula found in {} at {}; review before export.".format(sheet_name, cell.coordinate))
                        stats["excel_error_cells"] += int(cell_type == "e")
                    for column, value in zip(SOURCE_HEADERS, values):
                        cell_types[type(value).__name__] += 1
                        if value is None:
                            stats["missing_values_by_column"][column] += 1
                    writer.writerow([source.name, sheet_name, row_number] + [serialize(value) for value in values])
                    stats["exported_records"] += 1
                    stats["last_exported_source_row"] = row_number
                    if stats["exported_records"] % 100000 == 0:
                        print("{}: {:,} records exported".format(sheet_name, stats["exported_records"]), flush=True)
                if not header_seen:
                    raise ValueError("Empty worksheet: {}".format(sheet_name))
                stats["cell_types"] = dict(cell_types)
                stats["count_matches_reference"] = stats["exported_records"] == stats["expected_records"]
                audit["sheets"].append(stats)
                print("{}: {:,} records; {:,} fully blank rows skipped".format(sheet_name, stats["exported_records"], stats["fully_blank_rows_skipped"]), flush=True)

        workbook.close()
        workbook = None
        if sha256(source) != source_hash:
            raise RuntimeError("Source workbook changed during export; output was not published.")
        # Re-read with a CSV parser: physical line counts are unsafe with embedded newlines.
        counts = Counter()
        with csv_temp.open("r", encoding="utf-8", newline="") as handle:
            reader = csv.reader(handle)
            if next(reader) != list(CSV_HEADERS):
                raise RuntimeError("CSV header validation failed.")
            for row in reader:
                if len(row) != len(CSV_HEADERS):
                    raise RuntimeError("CSV column-count validation failed.")
                counts[row[1]] += 1
        if dict(counts) != {s["sheet"]: s["exported_records"] for s in audit["sheets"] if s["exported_records"]}:
            raise RuntimeError("CSV record counts do not reconcile to the worksheet export.")
        audit["exported_total"] = sum(counts.values())
        audit["csv_sha256"] = sha256(csv_temp)
        audit["csv_size_bytes"] = csv_temp.stat().st_size
        audit["source_unchanged"] = True
        audit["csv_record_counts_verified"] = True
        audit["status"] = "COUNTS_MATCH_REVIEW_BEFORE_IMPORT" if all(s["count_matches_reference"] and not s["excel_error_cells"] for s in audit["sheets"]) else "REVIEW_REQUIRED_DO_NOT_IMPORT"
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=audit_path.parent, suffix=".part", delete=False) as handle:
            audit_temp = Path(handle.name)
            json.dump(audit, handle, indent=2, ensure_ascii=False)
            handle.write("\n")
        # Hard links publish complete files without replacing an existing destination.
        os.link(csv_temp, output)
        os.link(audit_temp, audit_path)
        print("\nExported total: {:,}".format(audit["exported_total"]))
        print("Status: {}".format(audit["status"]))
        print("CSV: {}".format(output))
        print("Audit: {}".format(audit_path))
        print("No database connection was made. Review this output before importing.")
        return audit
    finally:
        if workbook is not None:
            workbook.close()
        for path in (csv_temp, audit_temp):
            if path is not None and path.exists():
                path.unlink()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project-root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = parser.parse_args()
    try:
        export(args.project_root)
    except Exception as exc:
        parser.exit(1, "Export stopped: {}\n".format(exc))


if __name__ == "__main__":
    main()
