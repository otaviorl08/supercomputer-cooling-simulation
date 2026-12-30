%% MODELO TERMICO - REFRIGERACAO DEDICADA X COMPARTILHADA
% Trabalho academico L2C - parametros hipoteticos para estudo numerico.
% Modelo concentrado (lumped): nao representa distribuicao espacial de temperatura.
% Execute este script a partir de qualquer pasta; os resultados serao gravados
% nas pastas results do diretorio raiz do projeto.

clearvars;
close all;
clc;

% Condicoes iniciais (definidas antes de qualquer utilizacao)
T_A0 = 24;       % Temperatura inicial do ar [°C]
T_L0 = 31.4;     % Temperatura inicial do circuito liquido [°C]
T_ext = 30;      % Parametro de referencia, nao utilizado na dinamica atual [°C]
COP = 5.0;       % Hipotese informativa, nao utilizado na dinamica atual

% Caminhos robustos relativos ao arquivo deste script
script_dir = fileparts(mfilename('fullpath'));
project_dir = fileparts(script_dir);
if isempty(script_dir)
    error('Salve o script como arquivo .m antes de executa-lo.');
end
pasta_figuras = fullfile(project_dir, 'results', 'figures');
pasta_dados = fullfile(project_dir, 'results', 'data');
pasta_animacoes = fullfile(project_dir, 'results', 'animations');

if ~exist(pasta_figuras, 'dir'), mkdir(pasta_figuras); end
if ~exist(pasta_dados, 'dir'), mkdir(pasta_dados); end
if ~exist(pasta_animacoes, 'dir'), mkdir(pasta_animacoes); end

%% 1. PARAMETROS FISICOS DO MODELO

% Volume A - Ar do CPD
V_A = 3600;          
rho_A = 1.20;        
cp_A = 1005;         

m_A = rho_A * V_A;   
C_A = m_A * cp_A;    


% Volume L - Circuito de refrigeracao liquida
V_L = 0.50;          
rho_L = 1000;        
cp_L = 4180;          

m_L = rho_L * V_L;   
C_L = m_L * cp_L;    


% Cargas termicas do supercomputador
Q_A = 119320;        
Q_L = 80600;         


% Capacidades de refrigeracao (hipoteticas)
Qref_A_max = 143180; 
Qref_L_max = 96720;

%%  CONTROLADOR PROPORCIONAL

% Temperaturas de referência (hipóteses acadêmicas)
T_A_set = 24;  % Temperatura-alvo do ar [°C]
T_L_set = 30;  % Temperatura-alvo do líquido [°C]

% Ganhos proporcionais
Kp_A = 20000;  % Ganho do ar [W/°C]
Kp_L = 20000;  % Ganho do líquido [W/°C]

%%  SOLICITACAO INICIAL DE REFRIGERACAO

% Erros iniciais de temperatura
erro_A = T_A0 - T_A_set;
erro_L = T_L0 - T_L_set;

% Solicitação de refrigeração
Qsol_A = max(0, Kp_A * erro_A);
Qsol_L = max(0, Kp_L * erro_L);

% Exibir resultados
fprintf('\n--- CONTROLADOR PROPORCIONAL ---\n');

fprintf('Erro inicial do ar: %.2f °C\n', erro_A);
fprintf('Erro inicial do liquido: %.2f °C\n', erro_L);

fprintf('Solicitacao do ar: %.2f kW\n', Qsol_A/1000);
fprintf('Solicitacao do liquido: %.2f kW\n', Qsol_L/1000);
fprintf('Solicitacao total: %.2f kW\n', ...
    (Qsol_A + Qsol_L)/1000);

%% ARQUITETURA DEDICADA

% Cada circuito possui capacidade independente

Qref_A_dedicada = min(Qsol_A, Qref_A_max);
Qref_L_dedicada = min(Qsol_L, Qref_L_max);

fprintf('\n--- REFRIGERACAO DEDICADA ---\n');

fprintf('Refrigeracao fornecida ao ar: %.2f kW\n', ...
    Qref_A_dedicada/1000);

fprintf('Refrigeracao fornecida ao liquido: %.2f kW\n', ...
    Qref_L_dedicada/1000);

fprintf('Refrigeracao total utilizada: %.2f kW\n', ...
    (Qref_A_dedicada + Qref_L_dedicada)/1000);

%% ARQUITETURA COMPARTILHADA

% Capacidade total instalada
Qref_total_compartilhada = Qref_A_max + Qref_L_max;

% Soma das solicitacoes
Qsol_total = Qsol_A + Qsol_L;

% Distribuicao da capacidade
if Qsol_total <= Qref_total_compartilhada

    Qref_A_compartilhada = Qsol_A;
    Qref_L_compartilhada = Qsol_L;

elseif Qsol_total > 0

    Qref_A_compartilhada = ...
        Qref_total_compartilhada * Qsol_A / Qsol_total;

    Qref_L_compartilhada = ...
        Qref_total_compartilhada * Qsol_L / Qsol_total;

else

    Qref_A_compartilhada = 0;
    Qref_L_compartilhada = 0;

end

fprintf('\n--- REFRIGERACAO COMPARTILHADA ---\n');

fprintf('Capacidade total: %.2f kW\n', ...
    Qref_total_compartilhada/1000);

fprintf('Refrigeracao fornecida ao ar: %.2f kW\n', ...
    Qref_A_compartilhada/1000);

fprintf('Refrigeracao fornecida ao liquido: %.2f kW\n', ...
    Qref_L_compartilhada/1000);

fprintf('Refrigeracao total utilizada: %.2f kW\n', ...
    (Qref_A_compartilhada + Qref_L_compartilhada)/1000);


% T_A0, T_L0, T_ext e COP foram definidos no inicio do script.
% T_ext e COP permanecem como parametros informativos e nao entram nas EDOs.

%% 2. VERIFICACAO DOS PARAMETROS

fprintf('CAPACIDADE TERMICA DO AR: %.2f J/K\n', C_A);
fprintf('CAPACIDADE TERMICA DO LIQUIDO: %.2f J/K\n', C_L);

fprintf('MASSA DE AR: %.2f kg\n', m_A);
fprintf('MASSA DE LIQUIDO: %.2f kg\n', m_L);

%% 3. DEFINICAO DO TEMPO DE SIMULACAO

t_final = 60 * 60;    % Tempo total de simulacao [s]
dt = 1;               % Intervalo de tempo [s]

t = 0:dt:t_final;     % Vetor de tempo [s]

fprintf('TEMPO TOTAL: %.0f segundos\n', t_final);
fprintf('NUMERO DE PONTOS: %d\n', length(t));

%% 4. INICIALIZACAO DAS VARIAVEIS DE ESTADO

T_A = zeros(size(t));    % Temperatura do ar [°C]
T_L = zeros(size(t));    % Temperatura do liquido [°C]

% Condicoes iniciais
T_A(1) = T_A0;
T_L(1) = T_L0;

fprintf('TEMPERATURA INICIAL DO AR: %.2f °C\n', T_A(1));
fprintf('TEMPERATURA INICIAL DO LIQUIDO: %.2f °C\n', T_L(1));

%% 5. DEFINICAO DA REFRIGERACAO

Qref_A = Qref_A_max;
Qref_L = Qref_L_max;


%% 6. RESOLUCAO NUMERICA - METODO DE EULER

for i = 1:length(t)-1

    % Variacao da temperatura do ar
    dT_A = (Q_A - Qref_A) / C_A;

    % Variacao da temperatura do liquido
    dT_L = (Q_L - Qref_L) / C_L;

    % Atualizacao das temperaturas
    T_A(i+1) = T_A(i) + dt * dT_A;
    T_L(i+1) = T_L(i) + dt * dT_L;

end

%% 7. VERIFICACAO DOS RESULTADOS

fprintf('\n--- RESULTADOS DA SIMULACAO ---\n');

fprintf('Temperatura inicial do ar: %.2f °C\n', T_A(1));
fprintf('Temperatura final do ar: %.2f °C\n', T_A(end));

fprintf('Temperatura inicial do liquido: %.2f °C\n', T_L(1));
fprintf('Temperatura final do liquido: %.2f °C\n', T_L(end));

%% 8. GRAFICO DA EVOLUCAO DAS TEMPERATURAS

figure;

plot(t/60, T_A, 'b-', 'LineWidth', 1.5);
hold on;

plot(t/60, T_L, 'r-', 'LineWidth', 1.5);

grid on;

xlabel('Tempo [min]');
ylabel('Temperatura [°C]');

title('Evolucao das temperaturas - modelo academico hipotetico');

legend('Ar do CPD', 'Circuito liquido', ...
       'Location', 'best');

hold off;

%% 9. DEFINICAO DOS CENARIOS DE REFRIGERACAO

% Cenario 1 - Refrigeracao superior a carga termica
Qref_A_cenarios = [Qref_A_max, Q_A, 0.8*Q_A];
Qref_L_cenarios = [Qref_L_max, Q_L, 0.8*Q_L];

% Identificacao dos cenarios
fator_cenario = [1.2, 1.0, 0.8];


%% 10. VERIFICACAO DAS TAXAS DE VARIACAO

for j = 1:3

    dT_A_cenario = (Q_A - Qref_A_cenarios(j)) / C_A;
    dT_L_cenario = (Q_L - Qref_L_cenarios(j)) / C_L;

    fprintf('\nCENARIO %.0f%%\n', fator_cenario(j)*100);

    fprintf('Taxa de variacao do ar: %.6f °C/s\n', ...
            dT_A_cenario);

    fprintf('Taxa de variacao do liquido: %.6f °C/s\n', ...
            dT_L_cenario);

end

%% 11. SIMULACAO DOS TRES CENARIOS

% Matrizes para armazenar as temperaturas
T_A_cenarios = zeros(length(t), 3);
T_L_cenarios = zeros(length(t), 3);

% Simulacao de cada cenario
for j = 1:3

    % Condicoes iniciais
    T_A_cenarios(1,j) = T_A0;
    T_L_cenarios(1,j) = T_L0;

    % Integracao numerica pelo metodo de Euler
    for i = 1:length(t)-1

        dT_A = (Q_A - Qref_A_cenarios(j)) / C_A;
        dT_L = (Q_L - Qref_L_cenarios(j)) / C_L;

        T_A_cenarios(i+1,j) = ...
            T_A_cenarios(i,j) + dt*dT_A;

        T_L_cenarios(i+1,j) = ...
            T_L_cenarios(i,j) + dt*dT_L;

    end
end

%% 12. GRAFICOS COMPARATIVOS DOS CENARIOS

figure;

% Grafico do volume de ar
subplot(2,1,1);

plot(t/60, T_A_cenarios(:,1), 'LineWidth', 1.5);
hold on;
plot(t/60, T_A_cenarios(:,2), 'LineWidth', 1.5);
plot(t/60, T_A_cenarios(:,3), 'LineWidth', 1.5);

grid on;
xlabel('Tempo [min]');
ylabel('Temperatura [°C]');
title('Comportamento termico - Ar do CPD');

legend('120% - Refrigeracao superior', ...
       '100% - Equilibrio termico', ...
       '80% - Refrigeracao insuficiente', ...
       'Location', 'best');

hold off;


% Grafico do volume liquido
subplot(2,1,2);

plot(t/60, T_L_cenarios(:,1), 'LineWidth', 1.5);
hold on;
plot(t/60, T_L_cenarios(:,2), 'LineWidth', 1.5);
plot(t/60, T_L_cenarios(:,3), 'LineWidth', 1.5);

grid on;
xlabel('Tempo [min]');
ylabel('Temperatura [°C]');
title('Comportamento termico - Circuito liquido');

legend('120% - Refrigeracao superior', ...
       '100% - Equilibrio termico', ...
       '80% - Refrigeracao insuficiente', ...
       'Location', 'best');

hold off;

%% 13. ANALISE QUANTITATIVA DOS CENARIOS

% Identificacao dos cenarios
nome_cenarios = {
    'Refrigeracao superior';
    'Equilibrio termico';
    'Refrigeracao insuficiente'
};

% Inicializacao das variaveis
saldo_A = zeros(3,1);
saldo_L = zeros(3,1);

taxa_A = zeros(3,1);
taxa_L = zeros(3,1);

variacao_A = zeros(3,1);
variacao_L = zeros(3,1);

% Extracao dos resultados
for j = 1:3

    % Saldo de potencia termica [W]
    saldo_A(j) = Q_A - Qref_A_cenarios(j);
    saldo_L(j) = Q_L - Qref_L_cenarios(j);

    % Taxa de variacao [°C/min]
    taxa_A(j) = (saldo_A(j)/C_A)*60;
    taxa_L(j) = (saldo_L(j)/C_L)*60;

    % Variacao total de temperatura [°C]
    variacao_A(j) = T_A_cenarios(end,j) - T_A0;
    variacao_L(j) = T_L_cenarios(end,j) - T_L0;

end

% Criacao da tabela
resultados = table( ...
    nome_cenarios, ...
    saldo_A, ...
    saldo_L, ...
    taxa_A, ...
    taxa_L, ...
    T_A_cenarios(end,:)', ...
    T_L_cenarios(end,:)', ...
    variacao_A, ...
    variacao_L, ...
    'VariableNames', { ...
    'Cenario', ...
    'Saldo_Ar_W', ...
    'Saldo_Liquido_W', ...
    'Taxa_Ar_C_min', ...
    'Taxa_Liquido_C_min', ...
    'Temperatura_Final_Ar_C', ...
    'Temperatura_Final_Liquido_C', ...
    'Variacao_Ar_C', ...
    'Variacao_Liquido_C'});

% Exibicao dos resultados
disp(' ');
disp('===== ANALISE QUANTITATIVA DOS CENARIOS =====');
disp(resultados);

%% 14. EXPORTACAO DOS RESULTADOS

% Exportar tabela para a pasta de dados definida no inicio do script
arquivo_csv = fullfile(pasta_dados, ...
    'analise_quantitativa_cenarios.csv');

writetable(resultados, arquivo_csv);

fprintf('\nArquivo CSV salvo em:\n%s\n', arquivo_csv);


%% SIMULACAO DINAMICA - CONTROLE DEDICADO X COMPARTILHADO

% Vetores de temperatura
T_A_ded = zeros(size(t));
T_L_ded = zeros(size(t));

T_A_comp = zeros(size(t));
T_L_comp = zeros(size(t));

% Condicoes iniciais
T_A_ded(1) = T_A(1);
T_L_ded(1) = T_L(1);

T_A_comp(1) = T_A(1);
T_L_comp(1) = T_L(1);

% Capacidades maximas
Qref_total = Qref_A_max + Qref_L_max;

%% CENARIO 2 - SOBRECARGA LOCALIZADA NO AR

% Novas cargas termicas do cenario
Q_A_cenario2 = 150000;  % 150 kW
Q_L_cenario2 = 80600;   % 80.6 kW

% Carga termica total
Q_total_cenario2 = Q_A_cenario2 + Q_L_cenario2;

fprintf('\n--- CENARIO 2: SOBRECARGA NO AR ---\n');

fprintf('Carga termica do ar: %.2f kW\n', ...
    Q_A_cenario2/1000);

fprintf('Carga termica do liquido: %.2f kW\n', ...
    Q_L_cenario2/1000);

fprintf('Carga termica total: %.2f kW\n', ...
    Q_total_cenario2/1000);

%% ETAPA 6 - SOLUCAO ANALITICA DO CENARIO 2

% Vetor de tempo
t_analitico = 0:1:3600;

% Parametros do modelo
C_A_ref = 4341600;
C_L_ref = 2090000;

Kp_A_ref = 20000;
Kp_L_ref = 20000;

Tset_A_ref = 24;
Tset_L_ref = 30;

T0_A_ref = 24;
T0_L_ref = 31.4;

Q_A_ref = 150000;
Q_L_ref = 80600;

% Solucao analitica - arquitetura compartilhada
T_eq_A = Tset_A_ref + Q_A_ref/Kp_A_ref;
T_eq_L = Tset_L_ref + Q_L_ref/Kp_L_ref;

T_A_analitico_comp = T_eq_A + ...
    (T0_A_ref - T_eq_A).*exp(-Kp_A_ref.*t_analitico/C_A_ref);

T_L_analitico_comp = T_eq_L + ...
    (T0_L_ref - T_eq_L).*exp(-Kp_L_ref.*t_analitico/C_L_ref);

% Solucao analitica - arquitetura dedicada
Q_A_max_ref = 143180;

T_sat_A = Tset_A_ref + Q_A_max_ref/Kp_A_ref;

t_sat_A = -(C_A_ref/Kp_A_ref)* ...
    log((T_eq_A-T_sat_A)/(T_eq_A-T0_A_ref));

% Antes da saturacao
T_A_analitico_ded = zeros(size(t_analitico));

idx_antes = t_analitico <= t_sat_A;
idx_depois = t_analitico > t_sat_A;

T_A_analitico_ded(idx_antes) = T_eq_A + ...
    (T0_A_ref-T_eq_A).* ...
    exp(-Kp_A_ref.*t_analitico(idx_antes)/C_A_ref);

% Depois da saturacao: saldo termico constante
T_A_analitico_ded(idx_depois) = T_sat_A + ...
    ((Q_A_ref-Q_A_max_ref)/C_A_ref).* ...
    (t_analitico(idx_depois)-t_sat_A);

% Circuito liquido dedicado: sem saturacao
T_L_analitico_ded = T_eq_L + ...
    (T0_L_ref-T_eq_L).*exp(-Kp_L_ref.*t_analitico/C_L_ref);

% Resultados analiticos
fprintf('\n--- SOLUCAO ANALITICA - CENARIO 2 ---\n');
fprintf('Temperatura de saturacao do ar: %.3f °C\n', T_sat_A);
fprintf('Instante de saturacao: %.1f s\n', t_sat_A);
fprintf('Ar compartilhado em 60 min: %.3f °C\n', ...
    T_A_analitico_comp(end));
fprintf('Ar dedicado em 60 min: %.3f °C\n', ...
    T_A_analitico_ded(end));
fprintf('Liquido compartilhado em 60 min: %.3f °C\n', ...
    T_L_analitico_comp(end));
fprintf('Liquido dedicado em 60 min: %.3f °C\n', ...
    T_L_analitico_ded(end));

%% GRAFICO DA SOLUCAO ANALITICA - CENARIO 2

figure;

plot(t_analitico/60, T_A_analitico_ded, ...
    'r-', 'LineWidth', 1.8);

hold on;

plot(t_analitico/60, T_A_analitico_comp, ...
    'b-', 'LineWidth', 1.8);

yline(T_sat_A, 'k--', 'Saturacao dedicada');

xlabel('Tempo (min)');
ylabel('Temperatura do ar (°C)');

title('Solucao analitica - Comparacao das arquiteturas');

legend('Ar dedicado', 'Ar compartilhado', ...
    'Local de saturacao', 'Location', 'best');

grid on;
hold off;

% Integracao temporal - Euler explicito
% O bloco abaixo simula o Cenario 2, com novas condicoes iniciais ja definidas.
for k = 1:length(t)-1

    %% CONTROLE DEDICADO

    erro_A_ded = T_A_ded(k) - T_A_set;
    erro_L_ded = T_L_ded(k) - T_L_set;

    Qsol_A_ded = max(0, Kp_A * erro_A_ded);
    Qsol_L_ded = max(0, Kp_L * erro_L_ded);

    Qref_A_ded = min(Qsol_A_ded, Qref_A_max);
    Qref_L_ded = min(Qsol_L_ded, Qref_L_max);

    % Balanco de energia
    dT_A_ded = (Q_A_cenario2 - Qref_A_ded) / C_A;
    dT_L_ded = (Q_L_cenario2 - Qref_L_ded) / C_L;

    % Atualizacao Euler
    T_A_ded(k+1) = T_A_ded(k) + dT_A_ded * dt;
    T_L_ded(k+1) = T_L_ded(k) + dT_L_ded * dt;


    %% CONTROLE COMPARTILHADO

    erro_A_comp = T_A_comp(k) - T_A_set;
    erro_L_comp = T_L_comp(k) - T_L_set;

    Qsol_A_comp = max(0, Kp_A * erro_A_comp);
    Qsol_L_comp = max(0, Kp_L * erro_L_comp);

    Qsol_total_comp = Qsol_A_comp + Qsol_L_comp;

    % Distribuicao da capacidade compartilhada
    if Qsol_total_comp <= Qref_total

        Qref_A_comp = Qsol_A_comp;
        Qref_L_comp = Qsol_L_comp;

    elseif Qsol_total_comp > 0

        Qref_A_comp = Qref_total * ...
            Qsol_A_comp / Qsol_total_comp;

        Qref_L_comp = Qref_total * ...
            Qsol_L_comp / Qsol_total_comp;

    else

        Qref_A_comp = 0;
        Qref_L_comp = 0;

    end

    % Balanco de energia
    dT_A_comp = (Q_A_cenario2 - Qref_A_comp) / C_A;
    dT_L_comp = (Q_L_cenario2 - Qref_L_comp) / C_L;

    % Atualizacao Euler
    T_A_comp(k+1) = T_A_comp(k) + dT_A_comp * dt;
    T_L_comp(k+1) = T_L_comp(k) + dT_L_comp * dt;

end

%% RESULTADOS DA SIMULACAO DINAMICA

fprintf('\n--- CONTROLE DINAMICO ---\n');

fprintf('Dedicado - Temperatura final do ar: %.2f °C\n', ...
    T_A_ded(end));

fprintf('Dedicado - Temperatura final do liquido: %.2f °C\n', ...
    T_L_ded(end));

fprintf('Compartilhado - Temperatura final do ar: %.2f °C\n', ...
    T_A_comp(end));

fprintf('Compartilhado - Temperatura final do liquido: %.2f °C\n', ...
    T_L_comp(end));

%% ETAPA 6 - SOLVER RK4 - ARQUITETURA COMPARTILHADA

% Inicializacao dos vetores RK4
T_A_RK4 = zeros(size(t));
T_L_RK4 = zeros(size(t));

% Condicoes iniciais
T_A_RK4(1) = T_A0;
T_L_RK4(1) = T_L0;

%% INTEGRACAO RK4 - ARQUITETURA COMPARTILHADA

for i = 1:length(t)-1

    % ===== CIRCUITO DE AR =====

    k1_A = (Q_A_cenario2 - Kp_A*(T_A_RK4(i)-T_A_set))/C_A;

    k2_A = (Q_A_cenario2 - Kp_A*(T_A_RK4(i)+dt*k1_A/2-T_A_set))/C_A;

    k3_A = (Q_A_cenario2 - Kp_A*(T_A_RK4(i)+dt*k2_A/2-T_A_set))/C_A;

    k4_A = (Q_A_cenario2 - Kp_A*(T_A_RK4(i)+dt*k3_A-T_A_set))/C_A;

    T_A_RK4(i+1) = T_A_RK4(i) + ...
        (dt/6)*(k1_A+2*k2_A+2*k3_A+k4_A);


    % ===== CIRCUITO LIQUIDO =====

    k1_L = (Q_L_cenario2 - Kp_L*(T_L_RK4(i)-T_L_set))/C_L;

    k2_L = (Q_L_cenario2 - Kp_L*(T_L_RK4(i)+dt*k1_L/2-T_L_set))/C_L;

    k3_L = (Q_L_cenario2 - Kp_L*(T_L_RK4(i)+dt*k2_L/2-T_L_set))/C_L;

    k4_L = (Q_L_cenario2 - Kp_L*(T_L_RK4(i)+dt*k3_L-T_L_set))/C_L;

    T_L_RK4(i+1) = T_L_RK4(i) + ...
        (dt/6)*(k1_L+2*k2_L+2*k3_L+k4_L);

end

%% RESULTADOS RK4 - ARQUITETURA COMPARTILHADA

fprintf('\n--- RESULTADOS RK4 ---\n');

fprintf('Temperatura final do ar: %.6f °C\n', ...
    T_A_RK4(end));

fprintf('Temperatura final do liquido: %.6f °C\n', ...
    T_L_RK4(end));

%% ETAPA 6.4 - COMPARACAO DOS ERROS NUMERICOS

% Erro absoluto ao longo do tempo - arquitetura compartilhada
erro_Euler_A = abs(T_A_comp - T_A_analitico_comp);
erro_Euler_L = abs(T_L_comp - T_L_analitico_comp);

erro_RK4_A = abs(T_A_RK4 - T_A_analitico_comp);
erro_RK4_L = abs(T_L_RK4 - T_L_analitico_comp);

% Erro absoluto no instante final
erro_final_Euler_A = erro_Euler_A(end);
erro_final_Euler_L = erro_Euler_L(end);

erro_final_RK4_A = erro_RK4_A(end);
erro_final_RK4_L = erro_RK4_L(end);

% Erro maximo durante toda a simulacao
erro_max_Euler_A = max(erro_Euler_A);
erro_max_Euler_L = max(erro_Euler_L);

erro_max_RK4_A = max(erro_RK4_A);
erro_max_RK4_L = max(erro_RK4_L);

% Exibicao dos resultados
fprintf('\n--- COMPARACAO DOS ERROS NUMERICOS ---\n');

fprintf('\nERRO ABSOLUTO FINAL:\n');
fprintf('Euler - Ar: %.10f °C\n', erro_final_Euler_A);
fprintf('Euler - Liquido: %.10f °C\n', erro_final_Euler_L);

fprintf('RK4 - Ar: %.10f °C\n', erro_final_RK4_A);
fprintf('RK4 - Liquido: %.10f °C\n', erro_final_RK4_L);

fprintf('\nERRO MAXIMO AO LONGO DA SIMULACAO:\n');
fprintf('Euler - Ar: %.10f °C\n', erro_max_Euler_A);
fprintf('Euler - Liquido: %.10f °C\n', erro_max_Euler_L);

fprintf('RK4 - Ar: %.10f °C\n', erro_max_RK4_A);
fprintf('RK4 - Liquido: %.10f °C\n', erro_max_RK4_L);


%% ETAPA 6.5 - ESTUDO DE CONVERGENCIA NUMERICA

% Passos temporais que serao avaliados
passos_dt = [10 5 2 1];

% Inicializacao dos vetores de resultados
erro_max_Euler_conv_A = zeros(size(passos_dt));
erro_max_Euler_conv_L = zeros(size(passos_dt));

erro_max_RK4_conv_A = zeros(size(passos_dt));
erro_max_RK4_conv_L = zeros(size(passos_dt));

% Loop para avaliar cada passo temporal
for j = 1:length(passos_dt)

    dt_conv = passos_dt(j);

    t_conv = 0:dt_conv:3600;

    % Inicializacao das temperaturas
    T_A_Euler_conv = zeros(size(t_conv));
    T_L_Euler_conv = zeros(size(t_conv));

    T_A_RK4_conv = zeros(size(t_conv));
    T_L_RK4_conv = zeros(size(t_conv));

    T_A_Euler_conv(1) = T0_A_ref;
    T_L_Euler_conv(1) = T0_L_ref;

    T_A_RK4_conv(1) = T0_A_ref;
    T_L_RK4_conv(1) = T0_L_ref;

    % Integracao numerica
    for i = 1:length(t_conv)-1

        % ===== EULER EXPLICITO =====

        dT_A = (Q_A_ref - Kp_A_ref * ...
            (T_A_Euler_conv(i)-Tset_A_ref))/C_A_ref;

        dT_L = (Q_L_ref - Kp_L_ref * ...
            (T_L_Euler_conv(i)-Tset_L_ref))/C_L_ref;

        T_A_Euler_conv(i+1) = ...
            T_A_Euler_conv(i) + dt_conv*dT_A;

        T_L_Euler_conv(i+1) = ...
            T_L_Euler_conv(i) + dt_conv*dT_L;


        % ===== RK4 - CIRCUITO DE AR =====

        k1 = (Q_A_ref - Kp_A_ref * ...
            (T_A_RK4_conv(i)-Tset_A_ref))/C_A_ref;

        k2 = (Q_A_ref - Kp_A_ref * ...
            (T_A_RK4_conv(i)+dt_conv*k1/2-Tset_A_ref))/C_A_ref;

        k3 = (Q_A_ref - Kp_A_ref * ...
            (T_A_RK4_conv(i)+dt_conv*k2/2-Tset_A_ref))/C_A_ref;

        k4 = (Q_A_ref - Kp_A_ref * ...
            (T_A_RK4_conv(i)+dt_conv*k3-Tset_A_ref))/C_A_ref;

        T_A_RK4_conv(i+1) = T_A_RK4_conv(i) + ...
            (dt_conv/6)*(k1+2*k2+2*k3+k4);


        % ===== RK4 - CIRCUITO LIQUIDO =====

        k1 = (Q_L_ref - Kp_L_ref * ...
            (T_L_RK4_conv(i)-Tset_L_ref))/C_L_ref;

        k2 = (Q_L_ref - Kp_L_ref * ...
            (T_L_RK4_conv(i)+dt_conv*k1/2-Tset_L_ref))/C_L_ref;

        k3 = (Q_L_ref - Kp_L_ref * ...
            (T_L_RK4_conv(i)+dt_conv*k2/2-Tset_L_ref))/C_L_ref;

        k4 = (Q_L_ref - Kp_L_ref * ...
            (T_L_RK4_conv(i)+dt_conv*k3-Tset_L_ref))/C_L_ref;

        T_L_RK4_conv(i+1) = T_L_RK4_conv(i) + ...
            (dt_conv/6)*(k1+2*k2+2*k3+k4);

    end

    % ===== SOLUCAO ANALITICA NOS MESMOS INSTANTES =====

    T_A_ref_conv = T_eq_A + ...
        (T0_A_ref-T_eq_A).*exp(-Kp_A_ref.*t_conv/C_A_ref);

    T_L_ref_conv = T_eq_L + ...
        (T0_L_ref-T_eq_L).*exp(-Kp_L_ref.*t_conv/C_L_ref);

    % ===== CALCULO DOS ERROS MAXIMOS =====

    erro_max_Euler_conv_A(j) = ...
        max(abs(T_A_Euler_conv-T_A_ref_conv));

    erro_max_Euler_conv_L(j) = ...
        max(abs(T_L_Euler_conv-T_L_ref_conv));

    erro_max_RK4_conv_A(j) = ...
        max(abs(T_A_RK4_conv-T_A_ref_conv));

    erro_max_RK4_conv_L(j) = ...
        max(abs(T_L_RK4_conv-T_L_ref_conv));

end

% ===== TABELA DE CONVERGENCIA =====

Tabela_Convergencia = table( ...
    passos_dt', ...
    erro_max_Euler_conv_A', ...
    erro_max_RK4_conv_A', ...
    erro_max_Euler_conv_L', ...
    erro_max_RK4_conv_L', ...
    'VariableNames', { ...
    'Passo_dt_s', ...
    'Erro_Euler_Ar_C', ...
    'Erro_RK4_Ar_C', ...
    'Erro_Euler_Liquido_C', ...
    'Erro_RK4_Liquido_C'});

fprintf('\n--- ESTUDO DE CONVERGENCIA NUMERICA ---\n');
disp(Tabela_Convergencia);

writetable(Tabela_Convergencia, ...
    fullfile(pasta_dados, 'estudo_convergencia_numerica.csv'));
fprintf('Tabela de convergencia exportada para results/data.\n');


%% ETAPA 7.1 - CARGAS TERMICAS VARIAVEIS

% Definicao dos intervalos de operacao (segundos)
tempo_1 = 600;   % 10 minutos
tempo_2 = 1800;  % 30 minutos
tempo_3 = 2700;  % 45 minutos
tempo_final = 3600; % 60 minutos

% Inicializacao dos vetores de carga termica
Q_A_variavel = zeros(size(t));
Q_L_variavel = zeros(size(t));

% Periodo 1: 0 a 10 minutos
Q_A_variavel(t < tempo_1) = 80000;
Q_L_variavel(t < tempo_1) = 50000;

% Periodo 2: 10 a 30 minutos
Q_A_variavel(t >= tempo_1 & t < tempo_2) = 120000;
Q_L_variavel(t >= tempo_1 & t < tempo_2) = 65000;

% Periodo 3: 30 a 45 minutos
Q_A_variavel(t >= tempo_2 & t < tempo_3) = 150000;
Q_L_variavel(t >= tempo_2 & t < tempo_3) = 80600;

% Periodo 4: 45 a 60 minutos
Q_A_variavel(t >= tempo_3 & t <= tempo_final) = 100000;
Q_L_variavel(t >= tempo_3 & t <= tempo_final) = 60000;

% Verificacao das cargas termicas
fprintf('\n--- ETAPA 7.1: CARGAS TERMICAS VARIAVEIS ---\n');

fprintf('Carga inicial do ar: %.2f kW\n', ...
    Q_A_variavel(1)/1000);

fprintf('Carga inicial do liquido: %.2f kW\n', ...
    Q_L_variavel(1)/1000);

fprintf('Carga maxima do ar: %.2f kW\n', ...
    max(Q_A_variavel)/1000);

fprintf('Carga maxima do liquido: %.2f kW\n', ...
    max(Q_L_variavel)/1000);

fprintf('Carga total maxima: %.2f kW\n', ...
    (max(Q_A_variavel)+max(Q_L_variavel))/1000);


%% ETAPA 7.2 - SIMULACAO DINAMICA COM CARGAS VARIAVEIS
% Metodo: Euler explicito

% Capacidades de refrigeracao
Q_A_max_ded = 143180;
Q_L_max_ded = 96720;

Q_total_max_comp = 239900;

% Inicializacao das temperaturas
T_A_ded_var = zeros(size(t));
T_L_ded_var = zeros(size(t));

T_A_comp_var = zeros(size(t));
T_L_comp_var = zeros(size(t));

% Condicoes iniciais
T_A_ded_var(1) = T_A0;
T_L_ded_var(1) = T_L0;

T_A_comp_var(1) = T_A0;
T_L_comp_var(1) = T_L0;

% Vetores de refrigeracao utilizada
Qref_A_ded_var = zeros(size(t));
Qref_L_ded_var = zeros(size(t));

Qref_A_comp_var = zeros(size(t));
Qref_L_comp_var = zeros(size(t));

% Integracao temporal
for i = 1:length(t)-1

    % ===== ARQUITETURA DEDICADA =====

    % Solicitacao de refrigeracao
    Qsol_A_ded = max(0, Kp_A * ...
        (T_A_ded_var(i)-T_A_set));

    Qsol_L_ded = max(0, Kp_L * ...
        (T_L_ded_var(i)-T_L_set));

    % Limitacao individual
    Qref_A_ded_var(i) = min(Qsol_A_ded, Q_A_max_ded);
    Qref_L_ded_var(i) = min(Qsol_L_ded, Q_L_max_ded);

    % Balanco de energia
    dT_A_ded = (Q_A_variavel(i)-Qref_A_ded_var(i))/C_A;
    dT_L_ded = (Q_L_variavel(i)-Qref_L_ded_var(i))/C_L;

    % Euler
    T_A_ded_var(i+1) = T_A_ded_var(i) + dt*dT_A_ded;
    T_L_ded_var(i+1) = T_L_ded_var(i) + dt*dT_L_ded;


    % ===== ARQUITETURA COMPARTILHADA =====

    % Solicitacao de refrigeracao
    Qsol_A_comp = max(0, Kp_A * ...
        (T_A_comp_var(i)-T_A_set));

    Qsol_L_comp = max(0, Kp_L * ...
        (T_L_comp_var(i)-T_L_set));

    Qsol_total_comp = Qsol_A_comp + Qsol_L_comp;

    % Distribuicao proporcional da capacidade
    if Qsol_total_comp <= Q_total_max_comp

        Qref_A_comp_var(i) = Qsol_A_comp;
        Qref_L_comp_var(i) = Qsol_L_comp;

    else

        Qref_A_comp_var(i) = Q_total_max_comp * ...
            Qsol_A_comp/Qsol_total_comp;

        Qref_L_comp_var(i) = Q_total_max_comp * ...
            Qsol_L_comp/Qsol_total_comp;

    end

    % Balanco de energia
    dT_A_comp = (Q_A_variavel(i)-Qref_A_comp_var(i))/C_A;
    dT_L_comp = (Q_L_variavel(i)-Qref_L_comp_var(i))/C_L;

    % Euler
    T_A_comp_var(i+1) = T_A_comp_var(i) + dt*dT_A_comp;
    T_L_comp_var(i+1) = T_L_comp_var(i) + dt*dT_L_comp;

end

% Registrar refrigeracao no ultimo instante
Qref_A_ded_var(end) = Qref_A_ded_var(end-1);
Qref_L_ded_var(end) = Qref_L_ded_var(end-1);

Qref_A_comp_var(end) = Qref_A_comp_var(end-1);
Qref_L_comp_var(end) = Qref_L_comp_var(end-1);

% Resultados finais
fprintf('\n--- ETAPA 7.2: RESULTADOS EULER ---\n');

fprintf('\nARQUITETURA DEDICADA:\n');
fprintf('Temperatura final do ar: %.3f °C\n', T_A_ded_var(end));
fprintf('Temperatura final do liquido: %.3f °C\n', T_L_ded_var(end));

fprintf('\nARQUITETURA COMPARTILHADA:\n');
fprintf('Temperatura final do ar: %.3f °C\n', T_A_comp_var(end));
fprintf('Temperatura final do liquido: %.3f °C\n', T_L_comp_var(end));


%% ETAPA 7.2 - GRAFICOS DAS CARGAS E TEMPERATURAS

tempo_min = t/60;

figure;

% Grafico 1 - Cargas termicas
subplot(2,1,1);

plot(tempo_min, Q_A_variavel/1000, 'r', 'LineWidth', 1.5);
hold on;
plot(tempo_min, Q_L_variavel/1000, 'b', 'LineWidth', 1.5);

xlabel('Tempo (min)');
ylabel('Carga termica (kW)');
title('Variacao das cargas termicas');
legend('Ar', 'Liquido', 'Location', 'best');
grid on;

% Grafico 2 - Temperaturas
subplot(2,1,2);

plot(tempo_min, T_A_ded_var, 'r--', 'LineWidth', 1.5);
hold on;
plot(tempo_min, T_A_comp_var, 'r', 'LineWidth', 1.5);

plot(tempo_min, T_L_ded_var, 'b--', 'LineWidth', 1.5);
plot(tempo_min, T_L_comp_var, 'b', 'LineWidth', 1.5);

xlabel('Tempo (min)');
ylabel('Temperatura (°C)');
title('Resposta termica - Euler explicito');

legend('Ar dedicado', 'Ar compartilhado', ...
       'Liquido dedicado', 'Liquido compartilhado', ...
       'Location', 'best');

grid on;


%% ETAPA 7.3 - SIMULACAO RK4 COM CARGAS TERMICAS VARIAVEIS

% Funcoes de derivada - arquitetura dedicada
f_ded = @(x, QA, QL) [ ...
    (QA - min(max(0, Kp_A*(x(1)-24)), Q_A_max_ded))/C_A; ...
    (QL - min(max(0, Kp_L*(x(2)-30)), Q_L_max_ded))/C_L ];

% Funcao de derivada - arquitetura compartilhada
f_comp = @(x, QA, QL) [ ...
    (QA - min(max(0, Kp_A*(x(1)-24)) + ...
    max(0, Kp_L*(x(2)-30)), Q_total_max_comp) .* ...
    max(0, Kp_A*(x(1)-24)) ./ ...
    max(max(0, Kp_A*(x(1)-24)) + ...
    max(0, Kp_L*(x(2)-30)), eps))/C_A; ...
    (QL - min(max(0, Kp_A*(x(1)-24)) + ...
    max(0, Kp_L*(x(2)-30)), Q_total_max_comp) .* ...
    max(0, Kp_L*(x(2)-30)) ./ ...
    max(max(0, Kp_A*(x(1)-24)) + ...
    max(0, Kp_L*(x(2)-30)), eps))/C_L ];

% Inicializacao dos vetores RK4
T_A_ded_RK4 = zeros(size(t));
T_L_ded_RK4 = zeros(size(t));

T_A_comp_RK4 = zeros(size(t));
T_L_comp_RK4 = zeros(size(t));

% Condicoes iniciais
T_A_ded_RK4(1) = T_A0;
T_L_ded_RK4(1) = T_L0;

T_A_comp_RK4(1) = T_A0;
T_L_comp_RK4(1) = T_L0;

% Loop de integracao RK4
for i = 1:length(t)-1

    % Cargas termicas no intervalo atual
    QA = Q_A_variavel(i);
    QL = Q_L_variavel(i);

    % ==========================================
    % ARQUITETURA DEDICADA
    % ==========================================

    x = [T_A_ded_RK4(i); T_L_ded_RK4(i)];

    k1 = f_ded(x, QA, QL);
    k2 = f_ded(x + (dt/2)*k1, QA, QL);
    k3 = f_ded(x + (dt/2)*k2, QA, QL);
    k4 = f_ded(x + dt*k3, QA, QL);

    x_novo = x + (dt/6)*(k1 + 2*k2 + 2*k3 + k4);

    T_A_ded_RK4(i+1) = x_novo(1);
    T_L_ded_RK4(i+1) = x_novo(2);

    % ==========================================
    % ARQUITETURA COMPARTILHADA
    % ==========================================

    x = [T_A_comp_RK4(i); T_L_comp_RK4(i)];

    k1 = f_comp(x, QA, QL);
    k2 = f_comp(x + (dt/2)*k1, QA, QL);
    k3 = f_comp(x + (dt/2)*k2, QA, QL);
    k4 = f_comp(x + dt*k3, QA, QL);

    x_novo = x + (dt/6)*(k1 + 2*k2 + 2*k3 + k4);

    T_A_comp_RK4(i+1) = x_novo(1);
    T_L_comp_RK4(i+1) = x_novo(2);

end

% Apresentacao dos resultados
fprintf('\n--- ETAPA 7.3: RESULTADOS RK4 ---\n');

fprintf('\nARQUITETURA DEDICADA:\n');
fprintf('Temperatura final do ar: %.3f °C\n', T_A_ded_RK4(end));
fprintf('Temperatura final do liquido: %.3f °C\n', T_L_ded_RK4(end));

fprintf('\nARQUITETURA COMPARTILHADA:\n');
fprintf('Temperatura final do ar: %.3f °C\n', T_A_comp_RK4(end));
fprintf('Temperatura final do liquido: %.3f °C\n', T_L_comp_RK4(end));

%% ETAPA 7.3 - COMPARACAO DOS ERROS EULER X RK4

erro_A_ded = abs(T_A_ded_var - T_A_ded_RK4);
erro_L_ded = abs(T_L_ded_var - T_L_ded_RK4);

erro_A_comp = abs(T_A_comp_var - T_A_comp_RK4);
erro_L_comp = abs(T_L_comp_var - T_L_comp_RK4);

fprintf('\n--- COMPARACAO EULER X RK4 ---\n');

fprintf('\nERRO MAXIMO - ARQUITETURA DEDICADA:\n');
fprintf('Ar: %.10f °C\n', max(erro_A_ded));
fprintf('Liquido: %.10f °C\n', max(erro_L_ded));

fprintf('\nERRO MAXIMO - ARQUITETURA COMPARTILHADA:\n');
fprintf('Ar: %.10f °C\n', max(erro_A_comp));
fprintf('Liquido: %.10f °C\n', max(erro_L_comp));


%% ETAPA 7.3 - GRAFICOS COMPARATIVOS EULER X RK4

tempo_min = t/60;

% Grafico 1 - Temperaturas do ar
figure;

subplot(2,1,1);

plot(tempo_min, T_A_ded_var, 'r--', 'LineWidth', 1.5);
hold on;
plot(tempo_min, T_A_ded_RK4, 'r', 'LineWidth', 1.2);

plot(tempo_min, T_A_comp_var, 'b--', 'LineWidth', 1.5);
plot(tempo_min, T_A_comp_RK4, 'b', 'LineWidth', 1.2);

xlabel('Tempo (min)');
ylabel('Temperatura (°C)');
title('Comparacao Euler x RK4 - Circuito de ar');

legend('Dedicada - Euler', 'Dedicada - RK4', ...
       'Compartilhada - Euler', 'Compartilhada - RK4', ...
       'Location', 'best');

grid on;

% Grafico 2 - Temperaturas do liquido
subplot(2,1,2);

plot(tempo_min, T_L_ded_var, 'r--', 'LineWidth', 1.5);
hold on;
plot(tempo_min, T_L_ded_RK4, 'r', 'LineWidth', 1.2);

plot(tempo_min, T_L_comp_var, 'b--', 'LineWidth', 1.5);
plot(tempo_min, T_L_comp_RK4, 'b', 'LineWidth', 1.2);

xlabel('Tempo (min)');
ylabel('Temperatura (°C)');
title('Comparacao Euler x RK4 - Circuito liquido');

legend('Dedicada - Euler', 'Dedicada - RK4', ...
       'Compartilhada - Euler', 'Compartilhada - RK4', ...
       'Location', 'best');

grid on;


%% ETAPA 8.1 - GRAFICOS CIENTIFICOS CONSOLIDADOS

% A pasta_figuras foi definida no inicio com caminho relativo ao script.

tempo_min = t/60;

% ==========================================
% FIGURA 1 - PERFIL DAS CARGAS TERMICAS
% ==========================================

figure('Name', 'Perfil das cargas termicas', ...
       'NumberTitle', 'off');

plot(tempo_min, Q_A_variavel/1000, ...
     'r', 'LineWidth', 2);

hold on;

plot(tempo_min, Q_L_variavel/1000, ...
     'b', 'LineWidth', 2);

xlabel('Tempo (min)');
ylabel('Carga termica (kW)');

title('Perfil temporal das cargas termicas');

legend('Circuito de ar', 'Circuito liquido', ...
       'Location', 'best');

xlim([0 60]);
grid on;
box on;

set(gca, 'FontSize', 11);

exportgraphics(gcf, ...
    fullfile(pasta_figuras, 'figura_8_1_cargas_termicas.png'), ...
    'Resolution', 300);


% ==========================================
% FIGURA 2 - RESPOSTA TERMICA DAS ARQUITETURAS
% ==========================================

figure('Name', 'Resposta termica das arquiteturas', ...
       'NumberTitle', 'off');

% Circuito de ar
subplot(2,1,1);

plot(tempo_min, T_A_ded_RK4, ...
     'r--', 'LineWidth', 2);

hold on;

plot(tempo_min, T_A_comp_RK4, ...
     'b', 'LineWidth', 2);

yline(24, 'k:', 'Temperatura alvo', ...
      'LineWidth', 1.2);

xlabel('Tempo (min)');
ylabel('Temperatura (°C)');

title('Resposta termica - Circuito de ar');

legend('Arquitetura dedicada', ...
       'Arquitetura compartilhada', ...
       'Temperatura alvo', ...
       'Location', 'best');

xlim([0 60]);
grid on;
box on;

set(gca, 'FontSize', 10);


% Circuito liquido
subplot(2,1,2);

plot(tempo_min, T_L_ded_RK4, ...
     'r--', 'LineWidth', 2);

hold on;

plot(tempo_min, T_L_comp_RK4, ...
     'b', 'LineWidth', 2);

yline(30, 'k:', 'Temperatura alvo', ...
      'LineWidth', 1.2);

xlabel('Tempo (min)');
ylabel('Temperatura (°C)');

title('Resposta termica - Circuito liquido');

legend('Arquitetura dedicada', ...
       'Arquitetura compartilhada', ...
       'Temperatura alvo', ...
       'Location', 'best');

xlim([0 60]);
grid on;
box on;

set(gca, 'FontSize', 10);

sgtitle('Comparacao termica: refrigeracao dedicada x compartilhada');

exportgraphics(gcf, ...
    fullfile(pasta_figuras, 'figura_8_1_resposta_termica.png'), ...
    'Resolution', 300);


fprintf('\n--- ETAPA 8.1: GRAFICOS CIENTIFICOS ---\n');
fprintf('Figuras salvas em: %s\n', pasta_figuras);


%% ETAPA 8.2 - INDICADORES DE DESEMPENHO TERMICO

% Temperaturas-alvo
Tset_ar = 24;
Tset_liquido = 30;

% ==========================================
% INDICADORES - ARQUITETURA DEDICADA
% ==========================================

Tmax_ar_ded = max(T_A_ded_RK4);
Tmedia_ar_ded = mean(T_A_ded_RK4);

Tmax_liq_ded = max(T_L_ded_RK4);
Tmedia_liq_ded = mean(T_L_ded_RK4);

tempo_acima_ar_ded = sum(T_A_ded_RK4(1:end-1) > Tset_ar)*dt/60;
tempo_acima_liq_ded = sum(T_L_ded_RK4(1:end-1) > Tset_liquido)*dt/60;

% ==========================================
% INDICADORES - ARQUITETURA COMPARTILHADA
% ==========================================

Tmax_ar_comp = max(T_A_comp_RK4);
Tmedia_ar_comp = mean(T_A_comp_RK4);

Tmax_liq_comp = max(T_L_comp_RK4);
Tmedia_liq_comp = mean(T_L_comp_RK4);

tempo_acima_ar_comp = sum(T_A_comp_RK4(1:end-1) > Tset_ar)*dt/60;
tempo_acima_liq_comp = sum(T_L_comp_RK4(1:end-1) > Tset_liquido)*dt/60;

% ==========================================
% DIFERENCAS ENTRE AS ARQUITETURAS
% ==========================================

dif_max_ar = max(abs(T_A_ded_RK4 - T_A_comp_RK4));
dif_max_liquido = max(abs(T_L_ded_RK4 - T_L_comp_RK4));

% ==========================================
% APRESENTACAO DOS RESULTADOS
% ==========================================

fprintf('\n--- ETAPA 8.2: INDICADORES TERMICOS ---\n');

fprintf('\nARQUITETURA DEDICADA:\n');
fprintf('Ar - Temperatura maxima: %.3f °C\n', Tmax_ar_ded);
fprintf('Ar - Temperatura media: %.3f °C\n', Tmedia_ar_ded);
fprintf('Ar - Tempo acima do alvo: %.2f min\n', tempo_acima_ar_ded);

fprintf('\nLiquido - Temperatura maxima: %.3f °C\n', Tmax_liq_ded);
fprintf('Liquido - Temperatura media: %.3f °C\n', Tmedia_liq_ded);
fprintf('Liquido - Tempo acima do alvo: %.2f min\n', tempo_acima_liq_ded);

fprintf('\nARQUITETURA COMPARTILHADA:\n');
fprintf('Ar - Temperatura maxima: %.3f °C\n', Tmax_ar_comp);
fprintf('Ar - Temperatura media: %.3f °C\n', Tmedia_ar_comp);
fprintf('Ar - Tempo acima do alvo: %.2f min\n', tempo_acima_ar_comp);

fprintf('\nLiquido - Temperatura maxima: %.3f °C\n', Tmax_liq_comp);
fprintf('Liquido - Temperatura media: %.3f °C\n', Tmedia_liq_comp);
fprintf('Liquido - Tempo acima do alvo: %.2f min\n', tempo_acima_liq_comp);

fprintf('\nDIFERENCA MAXIMA ENTRE ARQUITETURAS:\n');
fprintf('Circuito de ar: %.4f °C\n', dif_max_ar);
fprintf('Circuito liquido: %.4f °C\n', dif_max_liquido);

% ==========================================
% ORGANIZACAO EM TABELA
% ==========================================

Arquitetura = ["Dedicada"; "Dedicada"; ...
               "Compartilhada"; "Compartilhada"];

Circuito = ["Ar"; "Liquido"; "Ar"; "Liquido"];

Temperatura_Maxima_C = [Tmax_ar_ded; Tmax_liq_ded; ...
                        Tmax_ar_comp; Tmax_liq_comp];

Temperatura_Media_C = [Tmedia_ar_ded; Tmedia_liq_ded; ...
                       Tmedia_ar_comp; Tmedia_liq_comp];

Tempo_Acima_Alvo_min = [tempo_acima_ar_ded; ...
                        tempo_acima_liq_ded; ...
                        tempo_acima_ar_comp; ...
                        tempo_acima_liq_comp];

tabela_indicadores = table(Arquitetura, Circuito, ...
    Temperatura_Maxima_C, Temperatura_Media_C, ...
    Tempo_Acima_Alvo_min);

disp(' ');
disp('--- TABELA CONSOLIDADA DE INDICADORES ---');
disp(tabela_indicadores);

% Exportacao dos indicadores para a pasta_dados definida no inicio.

writetable(tabela_indicadores, ...
    fullfile(pasta_dados, 'indicadores_desempenho_termico.csv'));

fprintf('\nTabela salva em results/data/indicadores_desempenho_termico.csv\n');


%% ETAPA 8.3 - COMPARACAO VISUAL DAS ARQUITETURAS

% FIGURA 1 - TEMPERATURAS MAXIMAS
fig_max = figure('Name', 'Comparacao de temperaturas maximas', ...
                 'NumberTitle', 'off');

dados_maximos = [Tmax_ar_ded, Tmax_ar_comp; ...
                 Tmax_liq_ded, Tmax_liq_comp];

bar(dados_maximos);

set(gca, 'XTickLabel', {'Circuito de ar', 'Circuito liquido'});

ylabel('Temperatura maxima (°C)');
title('Comparacao das temperaturas maximas');

legend('Dedicada', 'Compartilhada', ...
       'Location', 'best');

grid on;
box on;


% FIGURA 2 - TEMPERATURAS MEDIAS
fig_med = figure('Name', 'Comparacao de temperaturas medias', ...
                 'NumberTitle', 'off');

dados_medios = [Tmedia_ar_ded, Tmedia_ar_comp; ...
                Tmedia_liq_ded, Tmedia_liq_comp];

bar(dados_medios);

set(gca, 'XTickLabel', {'Circuito de ar', 'Circuito liquido'});

ylabel('Temperatura media (°C)');
title('Comparacao das temperaturas medias');

legend('Dedicada', 'Compartilhada', ...
       'Location', 'best');

grid on;
box on;


% FIGURA 3 - DIFERENCA ENTRE ARQUITETURAS
fig_dif = figure('Name', 'Diferenca entre arquiteturas', ...
                 'NumberTitle', 'off');

diferencas = [Tmax_ar_ded - Tmax_ar_comp; ...
              Tmedia_ar_ded - Tmedia_ar_comp; ...
              Tmax_liq_ded - Tmax_liq_comp; ...
              Tmedia_liq_ded - Tmedia_liq_comp];

barh(diferencas);

yticks(1:4);

yticklabels({ ...
    'Temperatura maxima - ar', ...
    'Temperatura media - ar', ...
    'Temperatura maxima - liquido', ...
    'Temperatura media - liquido'});

xlabel('Diferenca de temperatura (°C)');
title('Vantagem termica da arquitetura compartilhada');

grid on;
box on;

xlim([0 max(diferencas)*1.20]);

for i = 1:length(diferencas)
    text(diferencas(i) + 0.005, i, ...
        sprintf('%.3f °C', diferencas(i)), ...
        'VerticalAlignment', 'middle');
end


% SALVAR FIGURAS
exportgraphics(fig_max, ...
    fullfile(pasta_figuras, 'figura_8_3_temperaturas_maximas.png'), ...
    'Resolution', 300);

exportgraphics(fig_med, ...
    fullfile(pasta_figuras, 'figura_8_3_temperaturas_medias.png'), ...
    'Resolution', 300);

exportgraphics(fig_dif, ...
    fullfile(pasta_figuras, 'figura_8_3_diferencas.png'), ...
    'Resolution', 300);

fprintf('\n--- ETAPA 8.3: COMPARACAO VISUAL CONCLUIDA ---\n');
fprintf('Tres figuras comparativas foram geradas.\n');


%% ETAPA 8.4 - ANIMACAO CIENTIFICA DAS TEMPERATURAS

fprintf('\n--- ETAPA 8.4: ANIMACAO CIENTIFICA ---\n');

% Vetor de tempo em minutos
tempo_min = t / 60;

% Criar figura da animacao
fig_anim = figure('Name', 'Animacao termica das arquiteturas', ...
                  'NumberTitle', 'off');

% Limites dos eixos
limite_min = min([T_A_ded_RK4, T_A_comp_RK4, ...
                  T_L_ded_RK4, T_L_comp_RK4]) - 2;

limite_max = max([T_A_ded_RK4, T_A_comp_RK4, ...
                  T_L_ded_RK4, T_L_comp_RK4]) + 2;

% Configuracao dos eixos
hold on;
grid on;
box on;

xlim([0 max(tempo_min)]);
ylim([limite_min limite_max]);

xlabel('Tempo (min)');
ylabel('Temperatura (°C)');

title('Evolucao temporal das temperaturas');

% Linhas de temperatura-alvo
yline(Tset_ar, '--b', 'Alvo do ar');
yline(Tset_liquido, '--r', 'Alvo do liquido');

% Curvas inicialmente vazias
h_ar_ded = animatedline('Color', 'b', ...
                        'LineWidth', 2);

h_ar_comp = animatedline('Color', 'c', ...
                         'LineWidth', 2);

h_liq_ded = animatedline('Color', 'r', ...
                         'LineWidth', 2);

h_liq_comp = animatedline('Color', 'm', ...
                          'LineWidth', 2);

legend('Alvo do ar', ...
       'Alvo do liquido', ...
       'Ar - Dedicada', ...
       'Ar - Compartilhada', ...
       'Liquido - Dedicada', ...
       'Liquido - Compartilhada', ...
       'Location', 'best');

% Indicador de tempo
h_tempo = text(2, limite_max - 1, ...
               'Tempo: 0 min', ...
               'FontSize', 12, ...
               'FontWeight', 'bold');

% Nome do arquivo GIF
arquivo_gif = fullfile(pasta_figuras, '..', 'animations', ...
                       'animacao_evolucao_temperaturas.gif');

% Garantir que a pasta de animacoes exista
pasta_animacoes = fullfile(pasta_figuras, '..', 'animations');

if ~exist(pasta_animacoes, 'dir')
    mkdir(pasta_animacoes);
end

arquivo_gif = fullfile(pasta_animacoes, ...
                       'animacao_evolucao_temperaturas.gif');

% Limpar arquivo anterior, se existir
if exist(arquivo_gif, 'file')
    delete(arquivo_gif);
end


% Intervalo entre quadros da animacao
passo_animacao = 30;

% Indices dos quadros
indices_quadros = 1:passo_animacao:length(t);

% Armazenamento dos quadros
quadros = cell(1, length(indices_quadros));

fprintf('Capturando %d quadros...\n', length(indices_quadros));

% ETAPA 1 - CAPTURA DOS QUADROS
for n = 1:length(indices_quadros)

    k = indices_quadros(n);

    % Atualizar curvas
    clearpoints(h_ar_ded);
    clearpoints(h_ar_comp);
    clearpoints(h_liq_ded);
    clearpoints(h_liq_comp);

    addpoints(h_ar_ded, tempo_min(1:k), T_A_ded_RK4(1:k));
    addpoints(h_ar_comp, tempo_min(1:k), T_A_comp_RK4(1:k));

    addpoints(h_liq_ded, tempo_min(1:k), T_L_ded_RK4(1:k));
    addpoints(h_liq_comp, tempo_min(1:k), T_L_comp_RK4(1:k));

    % Atualizar indicador de tempo
    h_tempo.String = sprintf('Tempo: %.1f min', tempo_min(k));

    drawnow;

    % Capturar quadro
    frame = getframe(fig_anim);
    quadros{n} = frame2im(frame);

end

fprintf('Captura concluida: %d quadros.\n', length(quadros));

% ETAPA 2 - CONVERTER E GRAVAR O GIF
% Usar a mesma paleta de cores em todos os quadros

[imagem_indice, mapa] = rgb2ind(quadros{1}, 256);

imwrite(imagem_indice, mapa, arquivo_gif, ...
        'gif', 'LoopCount', inf, ...
        'DelayTime', 0.05);

for n = 2:length(quadros)

    imagem_indice = rgb2ind(quadros{n}, mapa);

    imwrite(imagem_indice, mapa, arquivo_gif, ...
            'gif', 'WriteMode', 'append', ...
            'DelayTime', 0.05);

end

fprintf('GIF gravado com %d quadros.\n', length(quadros));
fprintf('Arquivo: %s\n', arquivo_gif);
fprintf('ETAPA 8.4 - ANIMACAO GERADA.\n');

hold off;


