function Rs = Rsys(Rod_matrix)
% Rsys Computes the system-wide reliability using the kim2016 formula
%   Input Rod_matrix (NxN) matrix of OD reliabilities
%   Output System reliability

    [rows, cols] = size(Rod_matrix);

    if rows ~= cols
        error('Input must be a square adjacency-style matrix.');
    end

    N = rows;

    % for single node
    if N < 2
        Rs = 0;
        return;
    end

    total_sum = sum(sum(Rod_matrix));

    % Remove self-loops (diagonal elements where o == d)
    diagonal_sum = trace(Rod_matrix);

    % Sum of R_od where o != d
    numerator = total_sum - diagonal_sum;

    % number of pairs
    denominator = N * (N - 1);

    % System Reliability
    Rs = numerator / denominator;

end
