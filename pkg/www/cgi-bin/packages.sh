#!/bin/sh
echo "Content-Type: application/json"
echo ""

if [ ! -f /var/lib/dpkg/status ]; then
  echo '{"error": "dpkg status file not found", "packages": []}'
  exit 0
fi

# Parse dpkg status and output JSON
echo '{'
echo '  "packages": ['

first=1
awk '
BEGIN { RS = ""; FS = "\n" }
{
  package = ""
  version = ""
  status = ""
  
  for (i = 1; i <= NF; i++) {
    if ($i ~ /^Package:/) {
      gsub(/^Package: /, "", $i)
      package = $i
    }
    if ($i ~ /^Version:/) {
      gsub(/^Version: /, "", $i)
      version = $i
    }
    if ($i ~ /^Status:/) {
      gsub(/^Status: /, "", $i)
      status = $i
    }
  }
  
  if (package != "" && status ~ /installed/) {
    printf "%s{\"package\": \"%s\", \"version\": \"%s\", \"status\": \"%s\"}\n", (NR > 1 ? "," : ""), package, version, status
  }
}
' /var/lib/dpkg/status

echo '  ]'
echo '}'

