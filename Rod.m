function R = Rod(Adj, wAdj, P_fail, k_limit)
% Rod computes the reliability for all pairs of origin-destination nodes.
% Implements the "Disjoint Event Path" method from Kim et al. (2016).
%
%   Adj Binary Adjacency Matrix (NxN)
%   wAd Weighted Adjacency Matrix (NxN)
%   P_fail Matrix of link failure probabilities (NxN)
%   k_limit Number of shortest paths to use (default 5)

    N = size(Adj, 1);
    R = zeros(N, N);

    if nargin < 4, k_limit = 5; end
    if nargin < 3 || isempty(P_fail)
        P_fail = zeros(N, N);
        P_fail(Adj ~= 0) = 0.05;
    end

    % reliability of each link
    R_link = 1 - P_fail;

    for o = 1:N
        for d = 1:N
            if o == d
                R(o, d) = 1.0;
                continue;
            end

            % first step described in the paper
            all_paths = find_all_paths(Adj, o, d);

            if isempty(all_paths)
                R(o, d) = 0.0;
                continue;
            end

            % shortest paths first because efficiency
            path_costs = cellfun(@(p) calculate_path_cost(p, wAdj), all_paths);
            [~, idx] = sort(path_costs);
            sorted_paths = all_paths(idx);

            % top k paths defined in the parameter
            k = min(length(sorted_paths), k_limit);
            E = sorted_paths(1:k);


            % P(D1) + P(D2) + etc etc etcr


            R_od_val = 0;
            for i = 1:k
                %paths already counted. better if they were available
                previous_paths = E(1:i-1);

                 %probability that each path is selected
                p_Di = recursive_disjoint_prob(E{i}, previous_paths, R_link);
                %total reliability. 1-rodval = all fail scenario
                R_od_val = R_od_val + p_Di;
            end

            R(o, d) = R_od_val;
        end
    end
end

% Helper probabilities
% P(A and not B) = P(A) - P(A and B)
function prob = recursive_disjoint_prob(target_path, constraints, R_link)

    if isempty(constraints)
        prob = calculate_path_prob(target_path, R_link);
        return;
    end

    current_constraint = constraints{1};
    remaining_constraints = constraints(2:end);

    term1 = recursive_disjoint_prob(target_path, remaining_constraints, R_link);

    combined_path_edges = union_paths(target_path, current_constraint);

    term2 = recursive_disjoint_prob(combined_path_edges, remaining_constraints, R_link);

    prob = term1 - term2;
end

% helper Calculate simple path
function p = calculate_path_prob(path, R_link)

    p = 1.0;

    if isvector(path) && size(path, 1) == 1
        for i = 1:(length(path)-1)
            u = path(i);
            v = path(i+1);
            p = p * R_link(u, v);
        end
    else
        edges = path;
        for i = 1:size(edges, 1)
            u = edges(i, 1);
            v = edges(i, 2);
            p = p * R_link(u, v);
        end
    end
end

% union paths
function edges = union_paths(pathA, pathB)
    edgesA = path_to_edges(pathA);
    edgesB = path_to_edges(pathB);

    %  remove duplicates
    all_edges = [edgesA; edgesB];
    edges = unique(all_edges, 'rows');
end

function edges = path_to_edges(path)
    if ~isvector(path) || size(path, 1) > 1
        edges = path;
        return;
    end

    edges = zeros(length(path)-1, 2);
    for i = 1:(length(path)-1)
        edges(i, :) = [path(i), path(i+1)];
    end
end

%  calculate Path Cost
function c = calculate_path_cost(path, wAdj)
    c = 0;
    for i = 1:(length(path)-1)
        c = c + wAdj(path(i), path(i+1));
    end
end

% dfs
function paths = find_all_paths(Adj, start_node, end_node)
    paths = {};
    stack = { [start_node] };

    while ~isempty(stack)
        current_path = stack{end};
        stack(end) = [];
        u = current_path(end);

        if u == end_node
            paths{end+1} = current_path;
            continue;
        end

        neighbors = find(Adj(u, :) > 0);
        for v = neighbors
            if ~any(current_path == v)
                stack{end+1} = [current_path, v];
            end
        end
    end
end
