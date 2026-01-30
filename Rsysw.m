
function Rsys = Rsysw(Rod)
% RSYSW Computes the average reliability for the system based on ART_2.
%
%   Rsys = Rsysw(Rod) returns the arithmetic mean of the reliability
%   values provided in the matrix Rod.
%
%   Inputs:
%       Rod - NxN matrix where Rod(i,j) is the reliability between
%             origin i and destination j rodw.
%
%   Outputs:
%       Rsys - The system average reliability (arithmetic mean).
%
%       Based on the definitions in ART_2:
%       The metric used is "Rarithmetic".
%       It is defined as the arithmetic mean of reliability "over all
%          connected ODs"
%  function ignores diagonal elements
%          and disconnected pairs

    % valid
    if nargin < 1 || isempty(Rod)
        error('Input Rod matrix is required.');
    end


    R_temp = Rod;
    n = size(R_temp, 1);

    % exclude self loops
    for i = 1:n
        R_temp(i, i) = NaN;
    end

    % od pairs.
    %  paper defines R_arithmetic over "connected ODs".
    %  entries with 0 represent disconnected pairs.
    connected_indices = find(~isnan(R_temp) & R_temp > 0);

    % no division by 0
    if isempty(connected_indices)
        warning('No connected OD pairs found (Reliability > 0). Returning 0.');
        Rsys = 0;
    else
        % compute
        Rsys = mean(R_temp(connected_indices));
    end

end
