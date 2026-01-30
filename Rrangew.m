function range_w = Rrangew(Rn_w)
% Rrangew Computes the range for ART_2 reliability metrics.
% Input Rn_w: vector of Nodal Reliabilities computed from Rodw
% Output range_w: The difference between the best and worst performing nodes

if isempty(Rn_w)
    range_w = 0;
    return;
end

% Identify the node with the highest rel
max_val = max(Rn_w);

% Identify the node with the lowest rel
min_val = min(Rn_w);

% difference
range_w = abs(max_val - min_val);;
