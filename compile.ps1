$ErrorActionPreference = "Stop"
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$javaHome = "C:\Program Files\Java\jdk-17"
$javac = Join-Path $javaHome "bin\javac.exe"

$libDir = Join-Path $projectDir "WebContent\WEB-INF\lib"
$classpath = ((Get-ChildItem -Path $libDir -Filter *.jar).FullName) -join ";"
$outDir = Join-Path $projectDir "WebContent\WEB-INF\classes"
$srcDir = Join-Path $projectDir "src"

if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

if (Test-Path (Join-Path $srcDir "db.properties")) {
    Copy-Item (Join-Path $srcDir "db.properties") $outDir -Force
}

$sources = (Get-ChildItem -Path $srcDir -Recurse -Filter *.java).FullName
& $javac -encoding UTF-8 -cp $classpath -d $outDir $sources

if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
