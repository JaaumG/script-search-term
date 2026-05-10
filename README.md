Esse projeto foi desenvolvido com o objetivo específico de auxiliar uma pesquisa em Sociologia Econômica a qual estuda o processo de modernização econômica no Brasil oitocentista.

A base de dados referente foram os livros disponíveis nos [Anais do Império](https://www25.senado.leg.br/web/atividade/anais/anais-do-imperio), disponíveis na seção de atividade legislativa no website do [Senado Federal](https://www25.senado.leg.br/web/atividade) os quais foram baixados no formato PDF e convertidos para TXT com o [converter.ps1](/converter.ps1), que utilizou da ferramenta [StirlingPDF](https://github.com/Stirling-Tools/Stirling-PDF).

A coleta de dados subsequente se deu através do [searcher.ps1](/searcher.ps1), buscando ocorrências de nomes de empresas em todos os livros disponíveis, indicando, respectivamente:

- **Ano**
- **Quantidade de ocorrências** 
- **Localização em linha**
- **Trecho, selecionado de ponto final à ponto final**

Esse script foi desenvolvido exclusivamente para essa pesquisa e pode ser utilizada para quaisquer tipo de pesquisas as quais busquem ocorrências em arquivos TXT. Entretanto, para tal, é necessário adaptar as linhas do código referentes às formas específicas que os arquivos TXT utilizados eram nomeados - por exemplo, "1850 Livro 1.txt".
