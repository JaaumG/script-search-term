function Write-ResultToFile($resultado_formatado, $search, $totalOcorrencias) {
    $pastaResultados = "Resultados"

    if (-not (Test-Path $pastaResultados)) {
        New-Item -ItemType Directory -Path $pastaResultados | Out-Null
    }

    $searchSafe = $search -replace '[\\/:*?"<>|]', '_'

    $arquivoSaida = Join-Path $pastaResultados "$searchSafe.md"

    $md = "# Resultado da busca: '$search'`n"
    $md += "Total de ocorrências: $totalOcorrencias`n`n"

    foreach ($resultado in $resultado_formatado) {
        $md += "`n## Ano: $($resultado.Ano)`n"
        $md += "- Livro: $($resultado.Livro)`n"
        $md += "- Linha: $($resultado.Linha)`n"
        $md += "- Trecho:`n"
        $md += "```n$($resultado.Trecho)`n``` `n`n"
    }

    Set-Content -Path $arquivoSaida -Value $md -Encoding UTF8

    Write-Host "Arquivo gerado em: $arquivoSaida"
}

function Expand-Result($result, $regex) {
    $conteudo = Get-Content $result.Path -Raw

    $index = $conteudo.IndexOf($result.Line)
    if ($index -lt 0) { return $null }

    $match = $regex.Match($result.Line)
    if (-not $match.Success) { return $null }

    $posicaoReal = $index + $match.Index

    $inicio = $posicaoReal
    while ($inicio -gt 0 -and $conteudo[$inicio] -notmatch "[.!?]") {
        $inicio--
    }

    $fim = $posicaoReal
    while ($fim -lt $conteudo.Length -and $conteudo[$fim] -notmatch "[.!?]") {
        $fim++
    }

    if ($inicio -ne 0) { $inicio++ }
    if ($fim -lt $conteudo.Length - 1) { $fim++ }

    return $conteudo.Substring($inicio, $fim - $inicio).Trim()
}

function Format-Result($result, $regex) {
    $nomeArquivo = $result.FileName

    $ano = $null
    $livro = $null

    if ($nomeArquivo -match '^(\d+)\s+Livro\s+(.+?)\.txt$'){
        $ano = $matches[1]
        $livro = $matches[2]
    }

    return [PSCustomObject]@{
        Ano    = $ano
        Livro  = $livro
        Linha  = $result.LineNumber
        Trecho = (Expand-Result $result $regex)
    }
}

while ($true) {
    $search = Read-Host "Digite o termo a ser pesquisado (ou 'sair' para encerrar)"
    if ($search -eq "sair") {
        break
    }

    $regex = New-Object System.Text.RegularExpressions.Regex(
        [regex]::Escape($search),
        [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
    )

    $resultados = Get-ChildItem -File | Select-String -Pattern $regex

    $ocorrencias = $resultados.Count

    if (!$resultados) {
        Write-Host "Nenhum resultado encontrado para '$search'."
        continue
    }

    Write-Host "Resultados encontrados para '$search', $($ocorrencias) ocorrência(s):"
    $resultado_formatado = foreach ($resultado in $resultados) {
        Format-Result $resultado $regex
    }

    $resultado_formatado | Format-Table -Wrap -AutoSize

    Write-Host "`nResumo de ocorrências por Ano e Livro:`n"

    $resultado_formatado |
    Group-Object Ano, Livro |
    Sort-Object Name |
    ForEach-Object {
        $ano, $livro = $_.Name -split ', '

        $linhas = ($_.Group | Select-Object -ExpandProperty Linha) -join ', '

        [PSCustomObject]@{
            Ano         = $ano
            Livro       = $livro
            Ocorrencias = $_.Count
            Linhas      = $linhas
        }
    } | ConvertTo-Csv

    Write-ResultToFile $resultado_formatado $search $ocorrencias

    Read-Host "Pressione ENTER para nova busca"
}