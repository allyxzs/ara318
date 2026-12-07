<div align="center">
  <img src="assets/logo-ara318.svg" alt="ARA 318 · ProbabiliX" width="560" />

  <h1>ARA 318 · ProbabiliX</h1>
  <p><strong>Transforme chances em números. Leia a distribuição inteira.</strong></p>

  <img src="https://img.shields.io/badge/Elixir-1.14%2B-6E4AA3?style=for-the-badge&logo=elixir&logoColor=white" alt="Elixir 1.14 ou superior" />
  <img src="https://img.shields.io/badge/modelo-Binomial-20B99A?style=for-the-badge" alt="Distribuição binomial" />
  <img src="https://img.shields.io/badge/dependências-zero-526DFA?style=for-the-badge" alt="Sem dependências externas" />
</div>

> **ARA 318** é um agente de probabilidade binomial para experiências com dois resultados possíveis: sucesso ou falha. Informe o número de tentativas, a chance de sucesso em cada uma e o evento que quer estudar.

## Probabilidade em movimento

![Captura do ARA 318 calculando probabilidades para dez tentativas com chance de sucesso de 50 por cento](assets/screenshot-binomial.svg)

### A massa de probabilidade se revela

![GIF animado mostrando a distribuição binomial de dez tentativas](assets/binomial-demo.gif)

## O que o ARA 318 calcula

Para `n` tentativas independentes, cada uma com chance `p` de sucesso, a variável aleatória `X` segue uma distribuição binomial:

\[
P(X=k)=\binom{n}{k}p^k(1-p)^{n-k}
\]

- **Probabilidade exata:** `P(X = k)`, para exatamente `k` sucessos.
- **Probabilidade por faixa:** `P(from ≤ X ≤ to)`, incluindo os dois extremos.
- **Distribuição acumulada:** `P(X ≤ to)`.
- **Resumo estatístico:** média `np`, variância `np(1-p)` e desvio padrão.
- **Gráfico no terminal:** mostra a massa de probabilidade ao redor do evento escolhido.
- **JSON:** exporta os parâmetros, o evento e as métricas para outros programas.

O cálculo da combinação usa logaritmos para reduzir problemas de overflow em valores intermediários.

## Instalação

### Requisitos

- Elixir 1.14 ou superior, com Mix.

### Compile o executável

```bash
git clone https://github.com/allyxzs/ara318.git
cd ara318
mix escript.build
```

O comando gera o executável `ara318` na raiz do projeto. Não há dependências externas.

## Exemplos

### Exatamente quatro sucessos em dez tentativas

```bash
./ara318 binomial --n 10 --p 0.5 --k 4
```

Saída resumida:

```text
Trials                 n = 10
Chance per trial       p = 0.50000000
Event                  P(X = 4)
Probability            0.20507813  (20.50781250%)
Cumulative P(X <= 4)   0.37695313

Mean                   5.00000000
Variance               2.50000000
Standard deviation    1.58113883
```

### Entre três e seis sucessos

```bash
./ara318 binomial --n 10 --p 0.5 --from 3 --to 6
```

O cálculo inclui `3` e `6`: `P(3 ≤ X ≤ 6)`. O resultado inclui também a probabilidade acumulada até o limite superior.

### Tentativas com chance baixa de sucesso

```bash
./ara318 binomial --n 40 --p 0.08 --k 5
```

`--p` deve estar entre `0` e `1`. Por exemplo, uma chance de `8%` é informada como `0.08`.

### Resposta para automações

```bash
./ara318 binomial --n 20 --p 0.3 --from 4 --to 8 --json
```

O JSON contém `trials`, `success_probability`, `event`, `mean`, `variance`, `standard_deviation` e `chart`.

## Opções da linha de comando

| Opção | Obrigatória | Descrição |
| --- | --- | --- |
| `--n` | Sim | Tentativas, entre `0` e `10.000` |
| `--p` | Sim | Probabilidade de sucesso por tentativa, entre `0` e `1` |
| `--k` | Uma das opções de evento | Sucessos exatos desejados |
| `--from` | Uma das opções de evento | Início da faixa de sucessos |
| `--to` | Uma das opções de evento | Fim inclusivo da faixa |
| `--json` | Não | Emite o relatório como JSON |

Use `--k` **ou** o par `--from` e `--to`. O programa valida os limites e informa combinações de parâmetros inválidas.

## Estrutura do projeto

```text
.
├── mix.exs
├── lib/
│   ├── ara318.ex          # PMF, CDF, faixa e estatísticas
│   └── ara318/cli.ex      # opções, validação e relatórios
└── assets/
    ├── logo-ara318.svg
    ├── screenshot-binomial.svg
    └── binomial-demo.gif
```

## Licença

Licença [MIT](LICENSE).

<div align="center"><sub>ARA 318 · ProbabiliX · Estatística para experimentar</sub></div>
