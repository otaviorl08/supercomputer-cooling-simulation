# Referências bibliográficas e fontes técnicas

Este diretório reúne as referências bibliográficas, publicações científicas, documentos técnicos e fontes de consulta relacionados ao desenvolvimento do projeto **Simulador de Refrigeração para Ambientes de Supercomputação**.

As referências foram selecionadas para apoiar os fundamentos de transferência de calor, modelagem matemática, métodos numéricos, sistemas de refrigeração de ambientes computacionais e desenvolvimento em MATLAB.

## 1. Publicações científicas

### 1.1 CFD4DC – Automated CFD framework for heat transfer analysis of data centers

SZELIGA, Wojciech; OLEKSIAK, Ariel; ROSZAK, Robert; GÓRZEŃSKI, Radosław. CFD4DC: Automated CFD framework for heat transfer analysis of data centers. *Applied Thermal Engineering*, v. 283, 2026, artigo 128982.

DOI: https://doi.org/10.1016/j.applthermaleng.2025.128982

**Contribuição para o projeto:** referência relacionada à análise térmica de data centers e à aplicação de ferramentas de dinâmica dos fluidos computacional (CFD). Serve como contexto científico para o problema de engenharia e para diferenciar a abordagem de modelo térmico concentrado adotada neste trabalho de uma simulação espacial CFD.

## 2. Referências de métodos numéricos e transferência de calor

### 2.1 Métodos numéricos

CHAPRA, Steven C.; CANALE, Raymond P. *Numerical Methods for Engineers*. 8. ed. McGraw-Hill Education, 2021.

**Aplicação no projeto:** fundamentos de métodos numéricos, integração de equações diferenciais ordinárias, método de Euler explícito, Runge-Kutta de quarta ordem, análise de erros e convergência numérica.

### 2.2 Transferência de calor e massa

BERGMAN, Theodore L.; LAVINE, Adrienne S.; INCROPERA, Frank P.; DEWITT, David P. *Fundamentals of Heat and Mass Transfer*. 8. ed. Wiley, 2018.

**Aplicação no projeto:** fundamentos de transferência de calor, conservação de energia, propriedades térmicas dos fluidos e formulação de balanços de energia em volumes de controle.

## 3. Documentação técnica de equipamentos

### 3.1 HPE Cray XD2000 – Data Sheet

HEWLETT PACKARD ENTERPRISE (HPE). *HPE Cray XD2000 Data Sheet*.

Documento técnico de referência para contextualização de infraestruturas de computação de alto desempenho (HPC).

**Contribuição para o projeto:** apoio à compreensão de arquiteturas de servidores HPC e de soluções de refrigeração aplicadas a ambientes de alta densidade computacional, incluindo refrigeração líquida direta.

**Observação:** as informações deste documento não foram utilizadas como fonte direta dos parâmetros hipotéticos do modelo matemático.

## 4. Material didático do curso

GONTIJO, Rafael Gabler. *Do cálculo à simulação computacional: fundamentos de métodos numéricos com aplicações*. Ementa e programa do curso, 2026.

**Contribuição para o projeto:** referência didática para a estruturação do trabalho e aplicação dos fundamentos de cálculo numérico, modelagem matemática, métodos de solução de equações diferenciais e implementação computacional.

## 5. Documentação oficial MATLAB

MATHWORKS. *MATLAB Documentation*.

Documentação oficial utilizada como fonte de consulta para desenvolvimento, implementação e visualização computacional.

- Documentação geral: https://www.mathworks.com/help/matlab/
- App Designer: https://www.mathworks.com/help/matlab/app-designer.html
- Função exportgraphics: https://www.mathworks.com/help/matlab/ref/exportgraphics.html
- Criação de interfaces gráficas: https://www.mathworks.com/help/matlab/creating_guis.html
- Função ode45: https://www.mathworks.com/help/matlab/ref/ode45.html

**Aplicação no projeto:** desenvolvimento de scripts, geração de gráficos, exportação de figuras, estruturação da interface gráfica e consulta sobre recursos de integração numérica.

**Observação:** a função `ode45` é indicada como referência complementar. O solver principal do projeto foi implementado com métodos numéricos próprios, utilizando Euler explícito e Runge-Kutta de quarta ordem.

## 6. Referência científica complementar

ALEGRETTI, C. F.; GONTIJO, R. G. An experimental investigation of thermomagnetic convection in a tall enclosure subjected to progressive field gradients. *International Communications in Heat and Mass Transfer*, v. 158, 2024, artigo 107846.

DOI: https://doi.org/10.1016/j.icheatmasstransfer.2024.107846

**Observação:** publicação relacionada à convecção termomagnética em uma cavidade. É uma referência complementar de pesquisa em transferência de calor, mas não constitui fundamentação direta do modelo de refrigeração desenvolvido neste projeto.

## 7. Considerações sobre as referências

Os parâmetros utilizados nas simulações acadêmicas foram definidos como hipóteses de engenharia e identificados no projeto. As referências bibliográficas fornecem fundamentação conceitual e técnica, mas não devem ser interpretadas como validação experimental dos valores adotados.

Os documentos integrais de terceiros não são distribuídos neste repositório público. São disponibilizadas suas informações bibliográficas e, quando disponíveis, ligações para consulta às fontes originais.

---

**Projeto:** Simulador de Refrigeração para Ambientes de Supercomputação

**Repositório:** https://github.com/otaviorl08/supercomputer-cooling-simulation