# Quem sobreviveu ao Titanic? Regressão logística em R

Projeto final da disciplina **Análise Estatística de Dados (2/2026)**, com o Prof. Dr. Felipe Batista da Silva.

**Aluno:** Vinícius Ribeiro Soares (RA 22511225)

## Objetivo

Descobrir quais características dos passageiros do Titanic aumentaram ou diminuíram a chance de sobreviver ao naufrágio e estimar essa chance para passageiros específicos. A técnica usada é a **regressão logística**.

O projeto foi inspirado em um exercício do livro *Statistics and Data Analysis for Financial Engineering* (Ruppert & Matteson, Seção 11.12.3), feito em sala, em que usei regressão logística para prever se uma casa tem ar-condicionado, e aqui o mesmo método é aplicado a dados reais do Kaggle.

## Dados

- **Fonte:** [Titanic – Machine Learning from Disaster (Kaggle)](https://www.kaggle.com/competitions/titanic/data), arquivo `train.csv`.
- **Tamanho:** 891 passageiros e 12 colunas.
- **Resposta:** `Survived` (1 = sobreviveu, 0 = morreu). Sobreviveram 342 passageiros (38%).
- **Explicativas usadas:** `Pclass` (classe), `Sex` (sexo), `Age` (idade), `SibSp` (irmãos/cônjuges a bordo), `Parch` (pais/filhos a bordo), `Fare` (tarifa) e `Embarked` (porto de embarque).

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `titanic_apresentacao.R` | Script com toda a análise, dividido em 11 blocos |
| `train.csv` | Dados originais do Kaggle |
| `figuras/` | Gráficos gerados pelo script |

## Como reproduzir

1. Instale o [R](https://www.r-project.org/) e o [RStudio](https://posit.co/download/rstudio-desktop/).
2. Baixe este repositório (**Code → Download ZIP**) e descompacte.
3. Abra `titanic_apresentacao.R` no RStudio.
4. Vá em **Session → Set Working Directory → To Source File Location**.
5. No Console, instale o pacote necessário (uma vez só): `install.packages("MASS")`.
6. Rode cada bloco selecionando as linhas e apertando **Ctrl+Enter**.

## Etapas da análise

| Bloco | O que faz |
|---|---|
| 1 | Lê os dados e conta os valores faltantes |
| 2 | Prepara os dados: converte categorias em fatores, preenche a idade (mediana por sexo e classe) e o porto de embarque, e descarta colunas inúteis |
| 3 | Tabelas de sobrevivência por sexo e por classe |
| 4 | Regressão logística com todas as variáveis (`glm`) |
| 5 | Seleção de variáveis pelo AIC (`stepAIC`) |
| 6 | Razões de chances (odds ratios) |
| 7 | Teste da razão de verossimilhança para cada variável (`drop1`) |
| 8 | Probabilidade de sobrevivência de Jack e Rose, do filme *Titanic* |
| 9 | Matriz de confusão, taxa de acerto e boxplot |
| 10 | Curvas de probabilidade por idade, sexo e classe |
| 11 | Estatísticas descritivas (média, mediana, desvio-padrão), histograma, gráfico de barras e testes de hipótese (qui-quadrado e teste t) |

## Estatísticas descritivas

As estatísticas da idade usam os valores originais, sem as 177 idades preenchidas na preparação dos dados.

| Variável | Média | Mediana | Desvio-padrão | Mínimo | Máximo |
|---|---|---|---|---|---|
| Idade (anos) | 29,7 | 28,0 | 14,5 | 0,42 | 80 |
| Tarifa | 32,2 | 14,5 | 49,7 | 0 | 512,3 |

Na tarifa, a média é mais que o dobro da mediana, porque poucas passagens de 1ª classe muito caras puxam a média para cima. Quem sobreviveu tinha idade média de 28,3 anos, contra 30,6 de quem morreu. A tarifa mediana de quem sobreviveu foi 26,0, contra 10,5 de quem morreu.

![Histograma da idade](figuras/histograma_idade.png)

![Sobrevivência por sexo](figuras/sobrevivencia_sexo.png)

## Testes de hipótese

Todos os testes usam nível de significância de 5%.

| Teste | Hipótese nula (H0) | Estatística | p-valor | Decisão |
|---|---|---|---|---|
| Qui-quadrado: sexo × sobrevivência | Sobrevivência independe do sexo | χ² = 260,7 | < 0,001 | Rejeita H0 |
| Qui-quadrado: classe × sobrevivência | Sobrevivência independe da classe | χ² = 102,9 | < 0,001 | Rejeita H0 |
| Teste t: idade × sobrevivência | Idade média igual nos dois grupos | t = 2,05 | 0,041 | Rejeita H0 |

A sobrevivência dependeu do sexo e da classe. Quem sobreviveu era, em média, um pouco mais jovem, mas o p-valor de 0,041 indica uma evidência mais fraca que a dos outros dois testes.

## Principais resultados do modelo

- **Primeiro olhar:** sobreviveram 74% das mulheres e 19% dos homens; 63% da 1ª classe, 47% da 2ª e 24% da 3ª.
- **Modelo final:** o `stepAIC` removeu `Parch`, `Fare` e `Embarked`, e o AIC caiu de 800,8 para 797,5. Ficaram classe, sexo, idade e `SibSp`, todas com p-valor < 0,001.
- **Razões de chances:**

| Variável | Razão de chances | Leitura |
|---|---|---|
| Sexo masculino | 0,066 | chance cerca de 15 vezes menor que a de uma mulher |
| 2ª classe | 0,271 | em relação à 1ª classe |
| 3ª classe | 0,077 | chance cerca de 13 vezes menor que a da 1ª classe |
| Idade (+10 anos) | 0,64 | mais velho, menos chance |
| SibSp (+1) | 0,69 | família maior, menos chance |

- **Jack e Rose:** Jack (homem, 20 anos, 3ª classe) teria 13% de chance de sobreviver; Rose (mulher, 17 anos, 1ª classe), 97%.
- **Acerto:** o modelo acerta 81% dos passageiros (87% dos que morreram e 70% dos que sobreviveram), contra 62% de quem chutasse que todos morreram.

![Curvas de probabilidade de sobrevivência](figuras/curvas_sobrevivencia.png)

![Boxplot das probabilidades previstas](figuras/boxplot_probabilidades.png)

## Limitações

- A taxa de acerto foi medida nos mesmos dados usados para ajustar o modelo, então tende a ser otimista.
- As 177 idades faltantes foram preenchidas com a mediana do grupo e não são as idades verdadeiras.

## Ferramentas

R, RStudio e o pacote MASS. O assistente de IA Claude (Anthropic) foi usado como apoio na escrita do código e da documentação.
