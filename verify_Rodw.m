% --- verify_Rodw.m ---
% Verification script for Rodw.m

clear; clc;

% Structure:
% Node 1 -> Node 2
% Node 1 -> Node 3 -> Node 2
%
% Edges:
% 1->2 (Weight 10)
% 1->3 (Weight 5)
% 3->2 (Weight 5)

Adj = [0 1 1;  % Node 1 connects to 2 and 3
       0 0 0;  % Node 2 is destination
       0 1 0]; % Node 3 connects to 2

wAdj = [0 10 5;
        0  0 0;
        0  5 0];

% Parameters
p = 0.9;         % Probability
k = 5;           % Max paths

% 3. Run Code
calc_link   = Rodw(Adj, wAdj, p, 'link', k);
calc_length = Rodw(Adj, wAdj, p, 'length', k);
calc_stop   = Rodw(Adj, wAdj, p, 'stop', k);
%  MANUAL CALCULATION

% Path A: 1 -> 2
%   - Edges: 1 (Direct)
%   - Length: 10
% Path B: 1 -> 3 -> 2
%   - Edges: 2 (1->3 and 3->2)
%   - Length: 5 + 5 = 10

% LINK RELIABILITY (Type = 'link')
%  Path A and Path B:
%   Union of edges has 3 distinct edges: (1->2), (1->3), (3->2)
%   N_union = 3
% Formula (Inclusion-Exclusion):
%   R = P(A) + P(B) - P(A intersect B)
%   R = p^1 + p^2 - p^3
expected_link = p^1 + p^2 - p^3;

% LENGTH RELIABILITY (Type = 'length')
% Intersection of Path A and Path B:
%   N_union = 10 + 5 + 5 = 20
% Formula (Inclusion-Exclusion):
%   R = P(A) + P(B) - P(A intersect B)
%   R = p^10 + p^10 - p^20
expected_length = p^10 + p^10 - p^20;

% STOP RELIABILITY (Type = 'stop')
% Intersection of Path A and Path B:
%   Union of nodes: {1, 2} U {1, 3, 2} = {1, 2, 3}
expected_stop = p^2 + p^3 - p^3;
% RESULTS

fprintf('Verification for Node 1 -> Node 2\n');
fprintf('Probability p: %.2f\n\n', p);

fprintf('LINK RELIABILITY:\n');
fprintf('  Manual Calculation: %.6f\n', expected_link);
fprintf('  Code Output:        %.6f\n', calc_link(1, 2));
if abs(expected_link - calc_link(1, 2)) < 1e-6
    fprintf('  >> SUCCESS: Link reliability matches.\n');
else
    fprintf('  >> FAIL: Link reliability mismatch.\n');
end

fprintf('\nLENGTH RELIABILITY:\n');
fprintf('  Manual Calculation: %.6f\n', expected_length);
fprintf('  Code Output:        %.6f\n', calc_length(1, 2));
if abs(expected_length - calc_length(1, 2)) < 1e-6
    fprintf('  >> SUCCESS: Length reliability matches.\n');
else
    fprintf('  >> FAIL: Length reliability mismatch.\n');
end

fprintf('\nSTOP RELIABILITY:\n');
fprintf('  Manual Calculation: %.6f\n', expected_stop);
fprintf('  Code Output:        %.6f\n', calc_stop(1, 2));
if abs(expected_stop - calc_stop(1, 2)) < 1e-6
    fprintf('  >> SUCCESS: Stop reliability matches.\n');
else
    fprintf('  >> FAIL: Stop reliability mismatch.\n');
end
