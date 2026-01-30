if exist('RouteAdj.mat', 'file')
    load('RouteAdj.mat');
else
    error('RouteAdj.mat not found. Please ensure the file is in the working directory.');
end

% Number of nodes
N = size(Adj, 1);

%STOPLIST
% 1: Boulais, 2: Brossolette, 3: Le Louvre, 4: Aire 8 Mai, 5: Gretay
% 6: M. Lilas, 7: La Gicquelais, 8: Anita Conti, 9: M. Patis, 10: M. Eglise
% 11: Couais, 12: ZA Le Rachat, 13: M. Mairie, 14: Gripay, 15: Oree du Bois

xy = zeros(N, 2);

xy(1,:)  = [2, 5];    % Boulais Pochetiere
xy(2,:)  = [4, 5];    % Brossolette
xy(3,:)  = [6, 5];    % Le Louvre
xy(4,:)  = [8, 5];    % Aire du 8 Mai
xy(5,:)  = [10, 5];   % Gretay

xy(7,:)  = [1, 3.5];  % La Gicquelais
xy(11,:) = [0, 1.5];  % Couais

xy(12,:) = [2.5, 2.5]; % ZA Le Rachat
xy(15,:) = [1.5, 0.5]; % Oree du Bois

xy(14,:) = [5, 6];
xy(8,:)  = [4.5, 3.5];

xy(6,:)  = [11, 3.5];  % Mordelles Lilas
xy(13,:) = [11, 1.5];  % Mordelles Mairie 
xy(9,:)  = [9, 3.5];   % Mordelles Patis
xy(10,:) = [9.5, 1.5]; % Mordelles Eglise

figure('Color', 'w', 'Position', [100, 100, 1000, 600]);
clf;
hold on;
axis equal off;

[i_row, j_col] = find(Adj);
for k = 1:length(i_row)
    u = i_row(k);
    v = j_col(k);

    pStart = xy(u,:);
    pEnd = xy(v,:);
    d = pEnd - pStart;

    quiver(pStart(1), pStart(2), d(1), d(2), 0, ...
           'Color', [0.6 0.6 0.6], 'LineWidth', 2, ...
           'MaxHeadSize', 0.1, 'AutoScale', 'off');
end

plot(xy(:,1), xy(:,2), 'o', 'MarkerFaceColor', [0.9 0.9 1], ...
     'MarkerEdgeColor', 'k', 'MarkerSize', 12, 'LineWidth', 1.5);

for i = 1:N
    text(xy(i,1), xy(i,2), num2str(i), ...
         'FontSize', 10, 'HorizontalAlignment', 'center', ...
         'FontWeight', 'bold', 'Color', 'k');
end

title('ROUTES Network');

print -dpng NetworkTopology.png
