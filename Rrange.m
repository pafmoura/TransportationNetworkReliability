function range_val = Rrange(R_nodes)
% Rrange Computes the range between the maximum and minimum reliability.
%   Input R_nodes: vector containing the nodal reliability for each station
%   Output range_val: reliability range

    if isempty(R_nodes)
        range_val = 0;
        warning('Input R_nodes vector is empty.');
        return;
    end

    % best performed station
    max_val = max(R_nodes);

    % worst performed station
    min_val = min(R_nodes);

    % difference
    range_val = abs(max_val - min_val);
end

