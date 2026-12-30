# Simulador de Refrigeração para Ambientes de Supercomputação

**Projeto acadêmico desenvolvido no curso “Do Cálculo à Simulação Computacional” (L2C).**

Este projeto desenvolve um modelo matemático e computacional simplificado para estudar a dinâmica térmica de um ambiente de supercomputação, considerando dois circuitos de remoção de calor: refrigeração do ar da sala e refrigeração líquida direta (DLC). O estudo compara duas arquiteturas conceituais: **refrigeração dedicada** e **refrigeração compartilhada**.

O modelo foi implementado em MATLAB, com integração numérica por Euler explícito e Runge-Kutta de quarta ordem (RK4), verificação numérica, simulações operacionais, visualizações científicas e uma interface desenvolvida no App Designer.

> **Escopo acadêmico:** os parâmetros apresentados nesta versão são hipóteses de modelagem adotadas para demonstrar os métodos do curso. Os resultados não representam o desempenho de uma instalação real nem substituem projeto, comissionamento ou validação experimental.

---

## 1. Problema de engenharia

Ambientes de computação de alta densidade precisam remover continuamente o calor gerado pelos equipamentos. Essa remoção pode ser organizada por sistemas de refrigeração dedicados a cada circuito ou por uma arquitetura compartilhada, na qual a capacidade total disponível pode ser redistribuída entre os circuitos conforme a solicitação térmica.

A questão estudada é:

**Como a distribuição da capacidade de refrigeração entre o circuito de ar e o circuito líquido influencia a resposta térmica do ambiente em condições normais, de sobrecarga localizada e de sobrecarga total?**

O trabalho compara:

- **Arquitetura dedicada:** cada circuito possui uma capacidade de refrigeração própria e independente.
- **Arquitetura compartilhada:** os dois circuitos utilizam uma capacidade total comum, que pode ser redistribuída proporcionalmente às solicitações térmicas.

A comparação considera a mesma capacidade total instalada nas duas arquiteturas.

## 2. Objetivos

### Objetivo geral

Desenvolver um simulador matemático em MATLAB para analisar e comparar a resposta térmica de arquiteturas de refrigeração dedicada e compartilhada em um ambiente de supercomputação simplificado.

### Objetivos específicos

- Representar o ambiente por volumes de controle térmicos concentrados.
- Aplicar o princípio da conservação de energia.
- Formular um sistema de equações diferenciais ordinárias (EDOs).
- Implementar métodos numéricos de Euler explícito e RK4.
- Comparar os resultados numéricos com soluções analíticas aplicáveis.
- Avaliar erro numérico e convergência.
- Simular cargas térmicas constantes e variáveis.
- Avaliar condições de sobrecarga e redistribuição de capacidade.
- Gerar gráficos, indicadores e animação da evolução térmica.
- Desenvolver uma interface interativa com MATLAB App Designer.

## 3. Modelo físico e matemático

### 3.1 Volumes de controle

O modelo considera dois volumes de controle térmicos:

| Identificação | Volume de controle | Representação |
|---|---|---|
| A | Ar do ambiente de computação | Massa de ar da sala |
| L | Circuito de refrigeração líquida | Massa de líquido do circuito DLC |

Cada volume é representado por uma temperatura média uniforme. Essa hipótese caracteriza um modelo concentrado (*lumped parameter model*).


### 3.2 Conservação de energia

Para o volume de controle do ar:

$$
C_A \frac{dT_A}{dt} = \dot{Q}_A - \dot{Q}_{ref,A}
$$

Para o volume de controle do líquido:

$$
C_L \frac{dT_L}{dt} = \dot{Q}_L - \dot{Q}_{ref,L}
$$

Em que:

- $C_A$, $C_L$: capacidades térmicas dos volumes, em J/K;
- $T_A$, $T_L$: temperaturas médias, em °C;
- $\dot{Q}_A$, $\dot{Q}_L$: cargas térmicas, em W;
- $\dot{Q}_{ref,A}$, $\dot{Q}_{ref,L}$: taxas de remoção de calor, em W;
- $t$: tempo, em segundos.

As capacidades térmicas são calculadas por:

$$
C = m c_p
$$

### 3.3 Controle proporcional

A solicitação de refrigeração de cada circuito é calculada por um controlador proporcional:

$$
e_i = T_i - T_{i,set}
$$

$$
\dot{Q}_{sol,i} = \max(0, K_{p,i} e_i)
$$

Em que $e_i$ é o desvio em relação à temperatura de referência, $T_{i,set}$ é o setpoint e $K_{p,i}$ é o ganho proporcional.

O controlador utilizado é proporcional puro. Portanto, pode existir erro permanente em regime, dependendo da carga térmica e dos parâmetros adotados.


### 3.4 Arquitetura dedicada

Na arquitetura dedicada, cada circuito possui seu próprio limite de capacidade:

$$
\dot{Q}_{ref,A,ded} =
\min(\dot{Q}_{sol,A}, 143.18 \text{ kW})
$$

$$
\dot{Q}_{ref,L,ded} =
\min(\dot{Q}_{sol,L}, 96.72 \text{ kW})
$$

A capacidade total instalada é de 239,90 kW.

### 3.5 Arquitetura compartilhada

Na arquitetura compartilhada, a capacidade total de 239,90 kW pode ser redistribuída entre os circuitos.

- Se a soma das solicitações for menor ou igual à capacidade total, ambas são atendidas integralmente.
- Se a soma das solicitações exceder a capacidade total, a capacidade disponível é distribuída proporcionalmente às solicitações de cada circuito.

Nesta simplificação acadêmica, não são impostos limites individuais de capacidade aos ramais da arquitetura compartilhada. Essa é uma hipótese explícita do modelo, e não uma afirmação sobre uma instalação real.

## 4. Parâmetros adotados

Os valores abaixo são hipóteses acadêmicas utilizadas nesta versão do simulador.

| Parâmetro | Ar | Líquido |
|---|---:|---:|
| Massa | 4.320 kg | 500 kg |
| Calor específico | 1.005 J/(kg·K) | 4.180 J/(kg·K) |
| Capacidade térmica | 4.341.600 J/K | 2.090.000 J/K |
| Carga térmica de referência | 119,32 kW | 80,60 kW |
| Capacidade dedicada | 143,18 kW | 96,72 kW |
| Temperatura inicial | 24,0 °C | 31,4 °C |
| Setpoint | 24,0 °C | 30,0 °C |
| Ganho proporcional \(K_p\) | 20.000 W/°C | 20.000 W/°C |

Outros parâmetros:

| Parâmetro | Valor |
|---|---:|
| Volume geométrico hipotético da sala | 3.600 m³ |
| Dimensões hipotéticas da sala | 30 × 30 × 4 m |
| Densidade do ar adotada | 1,20 kg/m³ |
| Volume de líquido adotado | 0,50 m³ |
| Densidade do líquido adotada | 1.000 kg/m³ |
| Capacidade total instalada | 239,90 kW |
| Margem utilizada no dimensionamento hipotético | 20% |
| COP de referência | 5 |
| Tempo de simulação de referência | 3.600 s |
| Passo de tempo de referência | 1 s |

O COP é registrado como parâmetro de referência, mas não participa diretamente das equações dinâmicas de temperatura desta versão.

## 5. Métodos numéricos e verificação

Foram implementados e avaliados:

- **Euler explícito:** método de primeira ordem, utilizado também na primeira versão da interface interativa.
- **Runge-Kutta de quarta ordem (RK4):** método de quarta ordem utilizado como comparação numérica.
- **Solução analítica:** utilizada nos casos em que as equações e condições permitem obter uma solução de referência.
- **Análise de erro:** comparação entre resultados numéricos e soluções de referência.
- **Convergência:** avaliação da redução do erro com a diminuição do passo de tempo.

A análise de convergência confirmou o comportamento esperado dos métodos: ordem 1 para Euler explícito e ordem 4 para RK4 nos testes realizados.

## 6. Cenários simulados e resultados

### 6.1 Cargas de referência

Para as cargas de referência de 119,32 kW no ar e 80,60 kW no líquido, as capacidades dedicadas são suficientes para atender às solicitações. Nesse caso, as arquiteturas apresentam a mesma resposta térmica final:

| Resultado | Ar | Líquido |
|---|---:|---:|
| Temperatura final | 29,97 °C | 34,03 °C |

### 6.2 Sobrecarga localizada no circuito de ar

Condições: carga de 150 kW no ar e 80,60 kW no líquido. A carga total é de 230,60 kW, inferior à capacidade total compartilhada de 239,90 kW.

| Arquitetura | Temperatura final do ar | Temperatura final do líquido |
|---|---:|---:|
| Dedicada | 35,76 °C | 34,03 °C |
| Compartilhada | 31,50 °C | 34,03 °C |

Na arquitetura dedicada, o circuito de ar atinge seu limite individual de 143,18 kW. Na compartilhada, a capacidade total é suficiente para atender às duas solicitações, permitindo que o circuito de ar receba a capacidade necessária.

### 6.3 Sobrecarga total

Condições: carga de 180 kW no ar e 100 kW no líquido, totalizando 280 kW. A demanda excede a capacidade instalada em 40,10 kW.

| Arquitetura | Temperatura final do ar | Temperatura final do líquido |
|---|---:|---:|
| Dedicada | 58,78 °C | 39,98 °C |
| Compartilhada | 54,59 °C | 48,66 °C |

A redistribuição proporcional da capacidade compartilhada altera a distribuição do déficit de refrigeração entre os circuitos. Neste cenário, a temperatura final do ar é menor na arquitetura compartilhada, enquanto a temperatura final do líquido é maior. Portanto, a arquitetura compartilhada não melhora necessariamente todos os indicadores ao mesmo tempo.

### 6.4 Cargas térmicas variáveis

Foi avaliado um perfil de carga ao longo de 60 minutos:

| Período | Carga do ar | Carga do líquido |
|---|---:|---:|
| 0–10 min | 80 kW | 50 kW |
| 10–30 min | 120 kW | 65 kW |
| 30–45 min | 150 kW | 80,60 kW |
| 45–60 min | 100 kW | 60 kW |

Resultados finais:

| Arquitetura | Temperatura final do ar | Temperatura final do líquido |
|---|---:|---:|
| Dedicada | 29,052 °C | 33,000 °C |
| Compartilhada | 29,039 °C | 33,000 °C |

Os resultados mostram respostas próximas para esse perfil específico de carga.

## 7. Visualização científica e interface

A etapa de visualização científica foi desenvolvida para facilitar a interpretação dos resultados obtidos pelo modelo matemático e permitir a comparação do comportamento térmico entre as arquiteturas de refrigeração dedicada e compartilhada.

A visualização inclui:

- Gráficos de cargas térmicas e respostas de temperatura.
- Indicadores de desempenho térmico.
- Comparação entre temperaturas máximas, médias e diferenças entre arquiteturas.
- Animação da evolução temporal das temperaturas.

Os resultados gráficos e os dados gerados pelas simulações estão organizados no diretório `results/`, incluindo figuras, arquivos CSV e animações.

### 7.1 Animação da evolução térmica

Foi desenvolvida uma animação para representar a evolução temporal das temperaturas dos circuitos de ar e líquido ao longo da simulação, permitindo acompanhar visualmente a resposta térmica do sistema.

Arquivo: `results/animations/animacao_evolucao_temperaturas.gif`

### 7.2 Interface interativa – MATLAB App Designer

Foi desenvolvido um aplicativo interativo utilizando MATLAB App Designer, permitindo configurar as cargas térmicas dos circuitos de ar e líquido, definir as temperaturas-alvo, executar as simulações e comparar os resultados das arquiteturas de refrigeração dedicada e compartilhada.

A implementação inicial da interface utiliza o método de Euler explícito para integração numérica das equações diferenciais.

O aplicativo foi avaliado em três cenários operacionais, com diferentes condições de carga térmica:

#### Cenário 1 – Operação normal

- Carga térmica do ar: 120 kW.
- Carga térmica do líquido: 80 kW.
- Carga térmica total: 200 kW.
- Status operacional: Operação normal.

![Cenário 1 - Operação normal](results/figures/app_cenario_1_operacao_normal.png)

#### Cenário 2 – Sobrecarga localizada

- Carga térmica do ar: 150 kW.
- Carga térmica do líquido: 80 kW.
- Carga térmica total: 230 kW.
- Status operacional: Sobrecarga localizada.

Neste cenário, a arquitetura dedicada apresenta limitação de capacidade no circuito de ar, enquanto a arquitetura compartilhada consegue redistribuir a capacidade disponível e atender à solicitação total.

![Cenário 2 - Sobrecarga localizada](results/figures/app_cenario_2_sobrecarga_localizada.png)

#### Cenário 3 – Sobrecarga total

- Carga térmica do ar: 180 kW.
- Carga térmica do líquido: 100 kW.
- Carga térmica total: 280 kW.
- Status operacional: Sobrecarga total.

Neste cenário, a carga térmica total ultrapassa a capacidade instalada de 239,90 kW, resultando em insuficiência de refrigeração nas duas arquiteturas. A distribuição de capacidade da arquitetura compartilhada produz respostas térmicas diferentes entre os circuitos.

![Cenário 3 - Sobrecarga total](results/figures/app_cenario_3_sobrecarga_total.png)

O aplicativo está disponível em:

`app/SimuladorRefrigeracao.mlapp`
## 8. Estrutura do repositório

```text
supercomputer-cooling-simulation/
│
├── matlab/
│   └── main_model_revisado.m
│
├── parameters/
├── verification/
├── scenarios/
│
├── app/
│   └── SimuladorRefrigeracao.mlapp
│
├── results/
│   ├── figures/
│   ├── animations/
│   └── data/
│
├── report/
├── references/
│   └── README.md
│
└── README.md
```

As pastas `parameters`, `verification`, `scenarios` e `report` estão reservadas para organização e expansão do projeto. As referências bibliográficas e técnicas estão descritas em `references/README.md`.

## 9. Como executar

### Requisitos

- MATLAB instalado.
- MATLAB App Designer disponível para abrir e executar o arquivo `.mlapp`.

### Executar o modelo principal

1. Clone ou baixe este repositório.
2. Abra o MATLAB.
3. Defina a pasta do projeto como diretório de trabalho.
4. Entre na pasta `matlab`.
5. Execute o arquivo:

```matlab
main_model_revisado
```

O script executa as simulações e gera os resultados previstos pelo código nas pastas de saída do projeto.

### Abrir a interface

No MATLAB, abra:

```text
app/SimuladorRefrigeracao.mlapp
```

Execute o aplicativo pelo App Designer.

> Os nomes e caminhos dos arquivos devem corresponder à versão efetivamente publicada no repositório.

## 10. Limitações do modelo

Esta versão foi desenvolvida para fins acadêmicos e possui limitações deliberadas:

- O modelo é concentrado e considera uma temperatura média por volume de controle.
- Não representa a distribuição espacial de temperatura, velocidade ou pressão.
- Não realiza simulação CFD.
- Não modela em detalhe a hidráulica do circuito, bombas, válvulas, trocadores de calor ou curvas de equipamentos.
- Os parâmetros e condições de contorno são hipóteses acadêmicas, não dados medidos de uma instalação.
- O controlador é proporcional puro e pode apresentar erro permanente.
- A arquitetura compartilhada utiliza uma regra simplificada de redistribuição proporcional, sem limites individuais dos ramais.
- Não há validação experimental nesta etapa.

Consequentemente, os resultados devem ser interpretados dentro das hipóteses e do domínio de validade do modelo.

## 11. Desenvolvimentos futuros

Como possibilidades de continuidade, após a conclusão do trabalho acadêmico, podem ser avaliados:

- Calibração dos parâmetros com dados reais.
- Inclusão de limites e características físicas dos equipamentos.
- Modelagem mais detalhada da interação entre os circuitos.
- Avaliação de estratégias de controle adicionais.
- Expansão para modelos espaciais e ferramentas CFD.
- Adaptação futura a um caso real de infraestrutura de supercomputação, mediante disponibilidade de dados e validação técnica.

Essas possibilidades não fazem parte do escopo validado desta versão.

## 12. Referências

As referências bibliográficas e técnicas, incluindo a ementa do curso, livros de métodos numéricos e transferência de calor, artigo científico sobre CFD em data centers, datasheet de HPC e documentação oficial MATLAB, estão organizadas em [`references/README.md`](references/README.md).

---

**Projeto acadêmico – L2C: Do Cálculo à Simulação Computacional.**
