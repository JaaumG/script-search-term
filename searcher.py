import re
from pathlib import Path


def write_result_to_file(resultado_formatado, search, total_ocorrencias):
    pasta_resultados = Path("Resultados")
    pasta_resultados.mkdir(exist_ok=True)

    search_safe = re.sub(r'[\\/:*?"<>|]', '_', search)

    arquivo_saida = pasta_resultados / f"{search_safe}.md"

    md = f"# Resultado da busca: '{search}'\n"
    md += f"Total de ocorrências: {total_ocorrencias}\n\n"

    for resultado in resultado_formatado:
        md += f"\n## Ano: {resultado['Ano']}\n"
        md += f"- Livro: {resultado['Livro']}\n"
        md += f"- Linha: {resultado['Linha']}\n"
        md += "- Trecho:\n"
        md += f"```\n{resultado['Trecho']}\n```\n\n"

    arquivo_saida.write_text(md, encoding="utf-8")

    print(f"Arquivo gerado em: {arquivo_saida}")


def expand_result(result, regex):
    try:
        conteudo = Path(result["Path"]).read_text(encoding="utf-8")
    except UnicodeDecodeError:
        conteudo = Path(result["Path"]).read_text(encoding="latin-1")

    linha = result["Line"]

    index = conteudo.find(linha)
    if index < 0:
        return None

    match = regex.search(linha)
    if not match:
        return None

    posicao_real = index + match.start()

    inicio = posicao_real
    while inicio > 0 and conteudo[inicio] not in ".!?":
        inicio -= 1

    fim = posicao_real
    while fim < len(conteudo) and conteudo[fim] not in ".!?":
        fim += 1

    if inicio != 0:
        inicio += 1

    if fim < len(conteudo) - 1:
        fim += 1

    return conteudo[inicio:fim].strip()


def format_result(result, regex):
    nome_arquivo = Path(result["Path"]).name

    ano = None
    livro = None

    match = re.match(r'^(\d+)\s+Livro\s+(.+?)\.txt$', nome_arquivo)

    if match:
        ano = match.group(1)
        livro = match.group(2)

    return {
        "Ano": ano,
        "Livro": livro,
        "Linha": result["LineNumber"],
        "Trecho": expand_result(result, regex)
    }


def search_in_files(search):
    regex = re.compile(re.escape(search), re.IGNORECASE)

    resultados = []

    for arquivo in Path(".").glob("*.txt"):
        try:
            linhas = arquivo.read_text(encoding="utf-8").splitlines()
        except UnicodeDecodeError:
            linhas = arquivo.read_text(encoding="latin-1").splitlines()

        for numero_linha, linha in enumerate(linhas, start=1):
            if regex.search(linha):
                resultados.append({
                    "Path": str(arquivo),
                    "FileName": arquivo.name,
                    "LineNumber": numero_linha,
                    "Line": linha
                })

    return resultados, regex


while True:
    search = input("Digite o termo a ser pesquisado (ou 'sair' para encerrar): ")

    if search.lower() == "sair":
        break

    resultados, regex = search_in_files(search)

    ocorrencias = len(resultados)

    if not resultados:
        print(f"Nenhum resultado encontrado para '{search}'.")
        continue

    print(f"\nResultados encontrados para '{search}', {ocorrencias} ocorrência(s):\n")

    resultado_formatado = [
        format_result(resultado, regex)
        for resultado in resultados
    ]

    for resultado in resultado_formatado:
        print(f"Ano   : {resultado['Ano']}")
        print(f"Livro : {resultado['Livro']}")
        print(f"Linha : {resultado['Linha']}")
        print(f"Trecho: {resultado['Trecho']}")
        print("-" * 80)

    print("\nResumo de ocorrências por Ano e Livro:\n")

    resumo = {}

    for item in resultado_formatado:
        chave = (item["Ano"], item["Livro"])

        if chave not in resumo:
            resumo[chave] = {
                "Ocorrencias": 0,
                "Linhas": []
            }

        resumo[chave]["Ocorrencias"] += 1
        resumo[chave]["Linhas"].append(str(item["Linha"]))

    for (ano, livro), dados in sorted(resumo.items()):
        print(f"Ano         : {ano}")
        print(f"Livro       : {livro}")
        print(f"Ocorrencias : {dados['Ocorrencias']}")
        print(f"Linhas      : {', '.join(dados['Linhas'])}")
        print("-" * 80)

    write_result_to_file(resultado_formatado, search, ocorrencias)

    input("\nPressione ENTER para nova busca...")