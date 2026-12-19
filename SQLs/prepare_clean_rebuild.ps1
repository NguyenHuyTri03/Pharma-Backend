$ErrorActionPreference = 'Stop'

$dumpFile = Join-Path $PSScriptRoot 'db_dump.sql'
$outputFile = Join-Path $PSScriptRoot 'rebuild_clean_database.sql'
$dummyFile = Join-Path $PSScriptRoot 'dummy_data.sql'

$dumpText = [System.IO.File]::ReadAllText(
    $dumpFile,
    [System.Text.Encoding]::Unicode
)

$lines = $dumpText -split "`r?`n"
$keptLines = [System.Collections.Generic.List[string]]::new()

foreach ($line in $lines) {
    if (
        $line -match '^INSERT\s+INTO|^LOCK\s+TABLES|^UNLOCK\s+TABLES' -or
        $line -match '/\*!40000\s+ALTER\s+TABLE.*(?:DISABLE|ENABLE)\s+KEYS'
    ) {
        continue
    }

    $cleanLine = [regex]::Replace(
        $line,
        '(?i)DEFINER\s*=\s*(?:`[^`]*`@`[^`]*`|`[^`]*`@[^\s]+|[^\s]+)',
        ''
    )

    [void]$keptLines.Add($cleanLine)
}

$header = @(
    '-- Clean rebuild of pharmacy_management.'
    '-- Schema and objects come from db_dump.sql; dump rows are excluded.'
    '-- Seed rows come from dummy_data.sql.'
    'SET NAMES utf8mb4;'
    'SET FOREIGN_KEY_CHECKS = 0;'
    ''
    'DROP DATABASE IF EXISTS `pharmacy_management`;'
    'CREATE DATABASE `pharmacy_management` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'
    'USE `pharmacy_management`;'
    ''
)

$dummyText = [System.IO.File]::ReadAllText(
    $dummyFile,
    [System.Text.Encoding]::UTF8
)

$outputText = ($header -join "`r`n") +
    "`r`n" +
    ($keptLines -join "`r`n") +
    "`r`n`r`n" +
    '-- Clean UTF-8 seed data follows.' +
    "`r`n" +
    $dummyText

[System.IO.File]::WriteAllText(
    $outputFile,
    $outputText,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host "Created $outputFile"
