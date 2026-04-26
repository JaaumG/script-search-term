$inputFolder = ""
$outputFolder = "./txt"
$apiKey = "c78eea25-4....."

$outputFormat = "txt"

if (!(Test-Path $outputFolder)) {
    New-Item -ItemType Directory -Path $outputFolder
}

$headers = @{
    "X-API-KEY" = $apiKey
}

# Web-App (https://github.com/Stirling-Tools/stirling-pdf) rodando pelo docker na porta 8080

Get-ChildItem -Path $inputFolder -Filter *.pdf -File | ForEach-Object {

    $filePath = $_.FullName
    $fileName = $_.BaseName

    $extension = if ($outputFormat -eq "rtf") { ".rtf" } else { ".txt" }
    $outputPath = Join-Path $outputFolder ($fileName + $extension)

    Write-Host "Processando: $filePath"

    try {
        Invoke-WebRequest `
            -Uri "http://localhost:8080/api/v1/convert/pdf/text" `
            -Method POST `
            -Headers $headers `
            -ContentType "multipart/form-data" `
            -Form @{
                fileInput    = Get-Item $filePath
                outputFormat = $outputFormat
            } `
            -OutFile $outputPath

        Write-Host "Salvo em: $outputPath"
    }
    catch {
        Write-Host "Erro ao processar: $filePath"
        Write-Host $_.Exception.Message
    }
}