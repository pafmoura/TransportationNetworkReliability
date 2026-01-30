%Loads network data, computes reliability metrics based on
%              ART_1 (Kim et al.) and ART_2 (Bhouri et al.), and saves results.


% Load Data
if exist('RouteAdj.mat', 'file')
    load('RouteAdj.mat');
    fprintf('Data loaded successfully from RouteAdj.mat\n');
else
    error('Error: RouteAdj.mat not found .');
end

% Check necessary variables
if ~exist('Adj', 'var') || ~exist('wAdj', 'var')
    error('Error: Adj or wAdj variables missing from .mat file.');
end

% Configuration Parameters
k_limit = 5;          %  k-shortest paths
p_fail_val = 0.05;    % fail probability for ART_1
p_op_val = 0.95;      % op probability for ART_2

fprintf('       CONFIGURATION PARAMETERS       \n');
fprintf('K-Shortest Paths Limit (k): %d\n', k_limit);
fprintf('ART_1 Link Failure Prob (P_fail): %.2f\n', p_fail_val);
fprintf('ART_2 Element Operating Prob (p): %.2f\n', p_op_val);
fprintf('========================================\n');

% =========================================================================
% ART_1 (Kim et al., 2016) Analysis
% =========================================================================
fprintf('\n--- Running ART_1 Analysis ---\n');

P_fail = zeros(size(Adj));
P_fail(Adj ~= 0) = p_fail_val;

% Compute OD Reliability (Rod)
ART1_Rod = Rod(Adj, wAdj, P_fail, k_limit);

% Compute Nodal Reliability (Rnode)
ART1_Rnode = Rnode(ART1_Rod);

% Compute Reliability Range (Rrange)
ART1_Range = Rrange(ART1_Rnode);

% Compute System Reliability (Rsys)
ART1_Rsys = Rsys(ART1_Rod);

fprintf('ART_1 System Reliability: %.4f\n', ART1_Rsys);
fprintf('ART_1 Reliability Range:  %.4f\n', ART1_Range);

% ART_2 (Bhouri et al., 2025) Analysis
fprintf('\nRunning ART_2 Analysis\n');

%  element operating probability (p)
p_val = p_op_val;

%  Link Reliability (Connectivity)
fprintf(' Link-based metrics\n');
ART2_Link_Rod  = Rodw(Adj, wAdj, p_val, 'link', k_limit);
ART2_Link_Rnode = Rnode(ART2_Link_Rod);
ART2_Link_Range = Rrangew(ART2_Link_Rnode);
ART2_Link_Rsys  = Rsysw(ART2_Link_Rod);

% Length Reliability (Distance Exposure)
fprintf(' Length-based metrics\n');
ART2_Len_Rod   = Rodw(Adj, wAdj, p_val, 'length', k_limit);
ART2_Len_Rnode  = Rnode(ART2_Len_Rod);
ART2_Len_Range  = Rrangew(ART2_Len_Rnode);
ART2_Len_Rsys   = Rsysw(ART2_Len_Rod);

%Stop Reliability (Nodal Exposure)
fprintf(' Stop-based metrics\n');
ART2_Stop_Rod   = Rodw(Adj, wAdj, p_val, 'stop', k_limit);
ART2_Stop_Rnode = Rnode(ART2_Stop_Rod);
ART2_Stop_Range = Rrangew(ART2_Stop_Rnode);
ART2_Stop_Rsys  = Rsysw(ART2_Stop_Rod);

%
% Save Results

output_filename = 'ReliabilityResults.mat';

save(output_filename, ...
    'ART1_Rod', 'ART1_Rnode', 'ART1_Range', 'ART1_Rsys', ...
    'ART2_Link_Rod', 'ART2_Link_Rnode', 'ART2_Link_Range', 'ART2_Link_Rsys', ...
    'ART2_Len_Rod', 'ART2_Len_Rnode', 'ART2_Len_Range', 'ART2_Len_Rsys', ...
    'ART2_Stop_Rod', 'ART2_Stop_Rnode', 'ART2_Stop_Range', 'ART2_Stop_Rsys');

fprintf('\n Results saved to %s\n', output_filename);
