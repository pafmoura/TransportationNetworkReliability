function R_n = Rnode(Rod_matrix)
% Rnode Computes the nodal reliability for each station.
%   Input Rod_matrix: (NxN) matrix where element (i,j) is the reliability from i to j
%   Output R_n: (Nx1) vector containing the nodal reliability for each station

    [rows, cols] = size(Rod_matrix);

    if rows ~= cols
        error('Input Rod_matrix must be a square matrix.');
    end

    N = rows;
    R_n = zeros(N, 1);

    for o = 1:N
        % Extract the row of reliabilities for origin 'o'
        row_vals = Rod_matrix(o, :);

        %  d=1 to n where d != o.
        sum_others = sum(row_vals) - Rod_matrix(o, o);

        % compute  average over (N-1) destinations
        if N > 1
            R_n(o) = sum_others / (N - 1);
        else
            R_n(o) = 0; % a single-node network
        end
    end
end
