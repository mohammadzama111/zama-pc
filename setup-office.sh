#!/usr/bin/env bash
# setup-office.sh - Word / Excel / PowerPoint files kholna, banana, badalna (LibreOffice).
# GUI nahi, headless: file -> file. .docx .xlsx .pptx .pdf sab.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PC="${PC_BIN:-$HERE/pc}"

"$PC" 'export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  libreoffice-writer libreoffice-calc libreoffice-impress \
  libreoffice-core fonts-dejavu fonts-noto-core fonts-liberation \
  fonts-noto-color-emoji >/dev/null
apt-get clean'

echo "==> test: ek xlsx banao aur pdf me badlo"
"$PC" 'cd /tmp && python3 - <<PY
import zipfile
# chhota sa valid xlsx
files = {
 "[Content_Types].xml": "<?xml version=\"1.0\"?><Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\"><Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/><Default Extension=\"xml\" ContentType=\"application/xml\"/><Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/><Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/></Types>",
 "_rels/.rels": "<?xml version=\"1.0\"?><Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/></Relationships>",
 "xl/workbook.xml": "<?xml version=\"1.0\"?><workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\"><sheets><sheet name=\"Sheet1\" sheetId=\"1\" r:id=\"rId1\"/></sheets></workbook>",
 "xl/_rels/workbook.xml.rels": "<?xml version=\"1.0\"?><Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/></Relationships>",
 "xl/worksheets/sheet1.xml": "<?xml version=\"1.0\"?><worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\"><sheetData><row r=\"1\"><c r=\"A1\" t=\"inlineStr\"><is><t>Zama PC</t></is></c><c r=\"B1\"><v>42</v></c></row></sheetData></worksheet>",
}
z = zipfile.ZipFile("/tmp/test.xlsx","w")
for k,v in files.items(): z.writestr(k,v)
z.close()
print("xlsx bana")
PY
soffice --headless --convert-to pdf --outdir /tmp /tmp/test.xlsx >/dev/null 2>&1
ls -l /tmp/test.pdf && echo "Excel -> PDF chala"
soffice --headless --convert-to csv --outdir /tmp /tmp/test.xlsx >/dev/null 2>&1
cat /tmp/test.csv'
