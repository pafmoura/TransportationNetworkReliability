function R = Rodw(Adj, wAdj, p, type, k_limit)
% RODW Computes reliability using the Power Model from Bhouri et al. (ART_2).
%
% INPUTS:
%   Adj     : Binary Adjacency Matrix
%   wAdj    : Weighted Adjacency Matrix COSTS!!!
%   p       : Operating probability parameter... 0.xx
%   type    : String 'link' (count edges) or 'length' (sum distances) or 'stop'
%   k_limit : def 5
%
%   R       : Reliability Matrix

    if nargin < 5, k_limit = 5; end
    if nargin < 4, type = 'link'; end

    N = size(Adj, 1);
    R = zeros(N, N);

    % all od pairs
    for o = 1:N
        for d = 1:N
            % sel reliability
            if o == d
                R(o, d) = 1.0;
                continue;
            end


            % dfs
            all_paths = find_all_paths(Adj, o, d);

            if isempty(all_paths)
                R(o, d) = 0.0;
                continue;
            end

            % kshortest
            path_costs = zeros(1, length(all_paths));
            for i = 1:length(all_paths)
                path_costs(i) = calculate_path_cost(all_paths{i}, wAdj);
            end

            % sort cost
            [~, idx] = sort(path_costs);
            sorted_paths = all_paths(idx);

            % only top k
            k = min(length(sorted_paths), k_limit);
            selected_paths = sorted_paths(1:k);

            % inc-exclusion

            reliability_sum = 0;

            for i = 1:(2^k - 1)
                subset_indices = [];
                for bit = 1:k
                   if bitget(i, bit)
                       subset_indices = [subset_indices, bit];
                   end
                end

                subset_size = length(subset_indices);

                % edges in the subset
                edge_list = [];

                for path_idx = subset_indices
                    p_nodes = selected_paths{path_idx};
                    % to edge list
                    for n = 1:(length(p_nodes)-1)
                        u = p_nodes(n);
                        v = p_nodes(n+1);
                        edge_list = [edge_list; u, v];
                    end
                end

                % union size
                Exponent_N = 0;

                if ~isempty(edge_list)
                    % duplicate remove
                    unique_edges = unique(edge_list, 'rows');

                    if strcmp(type, 'link')
                        % n = unique links
                        Exponent_N = size(unique_edges, 1);
                    elseif strcmp(type, 'length')
                        % n = sum of unique links
                        for e = 1:size(unique_edges, 1)
                            u = unique_edges(e, 1);
                            v = unique_edges(e, 2);
                            Exponent_N = Exponent_N + wAdj(u, v);
                        end

                    elseif strcmp(type, 'stop')
                        % N = number of stops
                        % all start and end points
                        all_nodes = [unique_edges(:,1); unique_edges(:,2)];
                        % unique stops involved
                        unique_nodes = unique(all_nodes);
                        Exponent_N = length(unique_nodes);
                    else
                        error('Invalid!!!! Use "link" or "length" or "stops".');
                    end
                end


                term_prob = p ^ Exponent_N;

                % based on size, add or remove
                if mod(subset_size, 2) == 1
                    reliability_sum = reliability_sum + term_prob;
                else
                    reliability_sum = reliability_sum - term_prob;
                end
            end

            %within 0-1
            R(o, d) = max(0, min(1, reliability_sum));
        end
    end
end

function cost = calculate_path_cost(path, wAdj)
    % sum weights of path
    cost = 0;
    for i = 1:(length(path)-1)
        cost = cost + wAdj(path(i), path(i+1));
    end
end


function paths = find_all_paths(Adj, start_node, end_node)
% FIND_ALL_PATHS Finds all simple paths between start_node and end_node.
% Uses a recursive Depth First Search.
%
% INPUTS:
%   Adj        : Adjacency matrix
%   start_node : Index of start node
%   end_node   : Index of end node
%
% OUTPUT:
%   paths      : Cell array where each cell is a vector of node indices

    paths = {};
    visited = false(1, size(Adj, 1));
    path_stack = [start_node];

    % DFS helper
    paths = dfs_recursive(Adj, start_node, end_node, visited, path_stack, paths);
end

function paths = dfs_recursive(Adj, u, target, visited, current_path, paths)
    visited(u) = true;

    if u == target
        paths{end+1} = current_path;
    else
        % neighbor explore and call
        neighbors = find(Adj(u, :) > 0);
        for i = 1:length(neighbors)
            v = neighbors(i);
            if ~visited(v)
                paths = dfs_recursive(Adj, v, target, visited, [current_path, v], paths);
            end
        end
    end

    % backtrack!!!
    visited(u) = false;
end
