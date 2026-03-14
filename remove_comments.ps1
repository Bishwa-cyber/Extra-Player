$files = Get-ChildItem -Recurse -Include *.dart

foreach ($file in $files) {
    Write-Host "Processing $($file.FullName)..."
    $content = Get-Content $file.FullName -Raw
    
    # Remove single-line comments (// ...)
    # But preserve URLs (http:// or https://)
    $content = $content -replace '(?m)(?<!http:|https:)\/\/.*$', ''
    
    # Remove multi-line comments (/* ... */)
    $content = $content -replace '(?s)\/\*.*?\*\/', ''
    
    # Remove trailing white space and empty lines
    $content = $content -replace '(?m)\s+$', ''
    
    [System.IO.File]::WriteAllText($file.FullName, $content)
}

Write-Host "Done! All comments removed from .dart files."
